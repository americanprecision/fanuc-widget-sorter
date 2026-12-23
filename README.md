# Fanuc Widget Sorter

A pick / scan / place exhibit at the American Precision Museum. A Fanuc
LR Mate 200iD/4S robot arm picks cylindrical widgets off a gravity-fed ramp,
passes each one over a QR code scanner, and places it on one of three sorted
ramps (red, blue, green) according to the code. When all six widgets are
sorted, it returns them to the main ramp in random order and starts again.

The exhibit shows the role of **sensors in industrial automation**: a robot
running a fixed program that responds to a variable input, here the class
read from each widget's QR code.

Full details are in the [technical specification](docs/technical-spec.md).

## Repository layout

| Path | Contents |
|---|---|
| `arduino/widget_sort/` | Arduino sketch: reads the scanner and orchestrates the robot |
| `fanuc/` | Fanuc teach pendant (TP) programs as `.LS` text listings; the driver is `CB_E2` |
| `docs/` | Technical specification |
| `hardware/wiring/` | Wiring schematic: KiCad 9.0 project, plus [SVG](hardware/wiring/wiring-schematic.svg) and [PDF](hardware/wiring/wiring-schematic.pdf) renderings |
| `CLAUDE.md` | Working notes for Claude Code, including the full interface details |

## How it works

Two programs cooperate over plain digital I/O lines, through optocouplers
that convert between the Arduino's 5 V and the Fanuc's 24 V and isolate the
two controllers:

- **Arduino Mega 2560** with a USB Host Shield reads QR codes from an
  inexpensive kiosk scanner and sends the robot one command at a time.
- **Fanuc TP program** `CB_E2` waits for each command, calls a small program
  that performs it (pick, scan, place, return), and acknowledges.

Each command uses a four-phase handshake: the Arduino sets three command
bits and raises a VALID line; the robot raises ACK; the Arduino drops VALID;
the robot drops ACK.

### Quick reference

| Signal | Direction | Arduino pin | Fanuc I/O |
|---|---|---|---|
| CMD_BIT_1 / 2 / 3 | Arduino -> Fanuc | 3 / 4 / 5 | DI104 / DI105 / DI106 |
| CMD_CODE_VALID | Arduino -> Fanuc | 2 | DI110 |
| WIDGET_ID_VALID | Arduino -> Fanuc | 6 | DI107 |
| WIDGET_ID_BIT_1 / 2 | Arduino -> Fanuc | 7 / 8 | DI108 / DI109 |
| FANUC_ACK | Fanuc -> Arduino | 23 | DO115 |

| Widget | QR code | TP bin programs |
|---|---|---|
| red | A | `CB_E2_*_BINB` |
| blue | B | `CB_E2_*_BINA` |
| green | C | `CB_E2_*_BINC` |

Note that the QR letters and the TP bin letters don't match for red and
blue. It works; just don't assume 'A' means BINA.

## Deploying

- **Arduino:** open `arduino/widget_sort/widget_sort.ino` in the Arduino IDE
  (it needs the USB Host Shield Library 2.0) and upload it to the Mega.
- **Fanuc:** the `.LS` files are readable listings, not loadable programs.
  Loading an edited `.LS` back needs the controller's ASCII Upload option or
  Roboguide; otherwise edits are made on the teach pendant. A full controller
  backup (Backup -> All of above) is kept on a dedicated USB drive at the
  museum. It holds the frames, position registers and other settings that
  the `.LS` files don't.

## Known issues

These don't affect the exhibit today; fix them next time the code is opened
for another reason.

- **Arduino pin 7** carries WIDGET_ID_BIT_1, but on the common USB Host
  Shield design it is also the MAX3421E reset line. If the scanner connection
  is ever flaky, suspect this first; moving the signal to a free pin (22
  upward, except 23) would remove the doubt.
- `myDigitalWrite()` is declared `bool` but returns nothing (undefined
  behavior in C++); it should be `void`.
- A handshake timeout freezes the Arduino (`while (true) {}`) with only a
  serial message. Staff get no visible sign that something is wrong.

## To do

- [ ] Record user frames, tool frame, PR[1]-PR[9], payload schedules and I/O
      assignments in `fanuc/controller-settings.md`
- [ ] Copy the full controller backup to a second location
- [ ] Document the baseplate position (photo, measurements) and add stops or
      marks so it can be restored
- [ ] Upload this repository's sketch to the Arduino to confirm it is the
      deployed version
- [ ] Add the ramp design files (`.f3d` + PrusaSlicer projects) to
      `hardware/ramps/`, with the needle roller details
- [ ] Write the operating instructions, with new photos

## Tools

Arduino IDE · KiCad 9.0 (schematic) · Autodesk Fusion (ramps) · PrusaSlicer

## License

MIT, copyright American Precision Museum. See [LICENSE](LICENSE).
