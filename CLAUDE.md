# Working notes for Claude

Read `README.md` first, then the technical specification in `docs/`. They
describe the exhibit, the hardware and the wiring. This file covers how to
work on the code. Current status and the to-do list live in the README, not
here.

## How I work

- I review and want to understand every line you write. Explain each change
  and why, and keep changes small enough to review as a diff.
- Use descriptive variable and function names. The code must be readable when
  I come back to it after months away.
- Comment the *why*, especially anything learned the hard way at the museum.
- Simplest solution first. For design questions, lay out the alternatives and
  their tradeoffs before converging; I decide the direction.
- Push back if you think I'm wrong. Don't just agree.
- Don't commit or push unless I ask.
- **The exhibit works.** Don't "clean up" or fix working code unless I ask;
  propose changes and let me decide. Known issues are listed in the README.

## How the system fits together

Two programs cooperate over plain digital I/O lines, through optocouplers
(Arduino 5 V <-> Fanuc 24 V):

- **Arduino** (`arduino/widget_sort/`, Arduino Mega 2560 + USB Host Shield)
  orchestrates: it reads QR codes from the USB scanner and tells the robot
  what to do next.
- **Fanuc TP program** (`fanuc/`, LR Mate 200iD/4S controller) executes:
  it waits for commands, moves the arm and gripper, and acknowledges.

### The interface contract

This is the part no single file shows. **Any change to it must be made on
both sides, and in the README/spec, together.**

Commands, Arduino -> Fanuc (3 code bits + valid strobe):

| Signal | Arduino pin | Fanuc input |
|---|---|---|
| CMD_BIT_1 | 3 | DI104 |
| CMD_BIT_2 | 4 | DI105 |
| CMD_BIT_3 | 5 | DI106 |
| CMD_CODE_VALID | 2 | DI110 |

Codes (BIT_1, BIT_2, BIT_3): 000 clear, 100 sort, 010 pick, 110 scan,
001 get scan status, 101 place, 011 return.

Widget class, Arduino -> Fanuc:

| Signal | Arduino pin | Fanuc input |
|---|---|---|
| WIDGET_ID_BIT_1 | 7 | DI108 |
| WIDGET_ID_BIT_2 | 8 | DI109 |
| WIDGET_ID_VALID | 6 | DI107 |

Encoding, Arduino `set_item_id()` -> Fanuc `CB_E2_READ` (sets R[1]):

| QR code | Widget class | BIT_1 / DI108 | BIT_2 / DI109 | R[1] | TP bin programs |
|---|---|---|---|---|---|
| 'A' | red | LOW | HIGH | 2 | `..._BINB` |
| 'B' | blue | HIGH | LOW | 1 | `..._BINA` |
| 'C' | green | HIGH | HIGH | 3 | `..._BINC` |
| anything else | no valid scan | LOW | LOW | 0 | (error) |

**Naming trap:** the Arduino's letters and the TP's bin letters don't match.
Red widgets ('A') go to the TP's bin **B** programs and blue ('B') to bin **A**.
It works; just don't assume 'A' means BINA.

WIDGET_ID_VALID (DI107) is not redundant: after the get-scan-status command,
`CB_E2` checks it to decide whether to rescan (`IF DI[107]=OFF, JMP LBL[4]`).

Acknowledge, Fanuc -> Arduino: **DO115 -> Arduino pin 23 (FANUC_ACK)**.

Every command uses a **four-phase handshake**, run by the driver program
`CB_E2`:

1. Arduino sets the code bits, then raises CMD_CODE_VALID (DI110).
2. `CB_E2_WAIT_CMD` waits 1 s, waits for DI110 ON, and decodes the bits into
   R[3]. `CB_E2` raises ACK (DO115).
3. Arduino drops VALID; `CB_E2_WAIT_CMDCLEAR` waits for DI110 OFF.
4. `CB_E2` drops ACK.

Where the motion happens differs by command, and the Arduino's timeouts match:

| Command | TP order in `CB_E2` | Motion happens | Arduino waits |
|---|---|---|---|
| sort, get scan status | ACK on, wait clear, ACK off | none | ACK high: regular; ACK low: regular |
| pick, scan, return | ACK on, **motion**, wait clear, ACK off | between ACK high and ACK low | ACK high: regular; ACK low: **motion** |
| place | **motion**, ACK on, wait clear, ACK off | before ACK high | ACK high: **motion**; ACK low: regular |

So for place, the Arduino learns the motion is done when ACK goes **high**;
for pick, scan and return, when ACK goes **low**. Any new motion command must
pick one pattern and set the Arduino's timeouts to match.

Keep this handshake; it is what keeps two independently-timed controllers in
step.

## Fanuc TP programs

- On the controller, TP programs are binary `.TP` files. The repository keeps
  the ASCII `.LS` listings, which are readable text.
- **Edited `.LS` files can only be loaded back** with the controller's ASCII
  Upload option or by converting in Roboguide. Otherwise changes are keyed in
  on the teach pendant by hand. So when proposing a TP change, give it as
  clear line-by-line pendant edits, not just a new file.
- Taught positions (`P[]`, position registers) were re-taught against the
  restored 2013 factory mastering and the exhibit runs flawlessly on them.
  Never edit position data by hand; points are re-taught on the robot.

### Program structure

- `CB_E2` is the driver: one-time init, then a main loop that accepts only
  sort (1) or return (6), then steps through the fixed command sequence.
  An out-of-sequence command jumps to an error label that shows a MESSAGE
  and ENDs the program.
- Every other program does one thing:
  - `CB_E2_WAIT_CMD`, `CB_E2_WAIT_CMDCLEAR`: the handshake waits (R[3] =
    decoded command).
  - `CB_E2_READ`: decodes the widget ID bits into R[1].
  - `CB_E2_PICK_*`, `CB_E2_PLACE_*`, `CB_E2_SCAN`: one motion each, using
    `Tool_Offset,PR[n]` approach/retreat offsets.
  - `CB_GRIP` / `CB_UNGRIP`: robot outputs RO[4] / RO[3] to the pneumatic
    gripper.
  - `CB_E2_UF_*`, `CB_UT_GRIPPER`, `CB_E2_PAYLOAD_*`: select user frame,
    tool frame (UTOOL 1) and payload schedule (1 empty, 2 full).
  - `CB_E2_PRNT_CMD`, `CB_E2_PRNT_R2`: show diagnostic MESSAGEs.
- R[2] is a progress marker: `CB_E2` sets it after each step, so after a stop
  `CB_E2_PRNT_R2` (and the timeout MESSAGEs) say how far the sequence got.
- User frames: feed UF 5, sorted ramps UF 6, scanner UF 9. The three sorted
  ramps share UF 6 deliberately: they are aligned in one row on the Lego
  baseplate.

### What the .LS files do *not* contain

The user and tool frame definitions, the position registers PR[1]-PR[9]
(the approach offsets), payload schedules and I/O configuration live in the
controller's system files, not in the programs. The `.LS` files alone can't
rebuild the exhibit; the full controller backup (Backup -> All of above) is
needed for that. A full backup is kept on a dedicated USB drive at the museum.

## Arduino

- The sketch folder name must match the `.ino` name (`widget_sort/`): the
  Arduino IDE requires it.
- Library: USB Host Shield Library 2.0 (`cdcacm.h`, `usbhub.h`).
- It can be compiled locally to catch errors before a museum visit, e.g.
  `arduino-cli compile --fqbn arduino:avr:mega arduino/widget_sort`.
  Uploading has to happen at the museum.
- Pins to avoid on the Mega with the USB Host Shield: 9 (INT), 10 (SS),
  50-53 (SPI). Pin 7 is used for WIDGET_ID_BIT_1 but is suspected to be the
  shield's MAX3421E reset line; see the README's known issues. Free pins
  from 22 upward (except 23, FANUC_ACK) are the place for new signals.

## Testing reality

- Only I can run either program, and only at the museum.
- So every change should come with a short test procedure: what to do and
  what to expect on the arm and in the Arduino serial monitor.
- `SCANNER_TEST`, `TEST` (simulated Fanuc ACKs) and `SKIP_SCAN` in the sketch
  exist for bench testing without the robot or scanner.
