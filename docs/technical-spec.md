# Fanuc Exhibit Technical Specification

December 22, 2026

# Introduction

The APM’s Fanuc Exhibit is built around the museum’s [Fanuc LR Mate 200iD 4S](https://www.fanucamerica.com/products/robots/series/lr-mate/lr-mate-200id-4s) 6-DoF robotic arm provisioned with a pneumatic gripper for its end-of-arm tooling. We have created a Pick/Scan/Place application where the robot arm picks cylindrical widgets off of a gravity-fed ramp, scans the bottom of the widgets across a QR code scanner (each widget has a QR code attached to its bottom face) and, based on the scanned code, places the widget onto one of three smaller gravity-fed ramps.  After sorting all of the widgets, the robot arm returns the widgets to the main feed ramp in a randomized order and repeats the Pick/Scan/Place operation.

The purpose of this exhibit is to display the role of sensors in industrial automation and how they can be integrated with robotic systems to enable programmed responses to variable inputs: in our case the variable input is the scanned QR code identifying a widget’s  “class”.

# Widgets

We employ six 1” diameter cylindrical widgets each having a stem on top allowing it to be grabbed by the pneumatic gripper.  There is a QR code on the underside of each widget; QR codes are inset so they don’t wear out from repeated movement across the ramps’ needle rollers. There are three “classes” of widgets:  red, blue and green, with the class of each widget encoded on its QR code and displayed by a colored line drawn around the circumference of each widget.  There are two widgets in each of the three classes.

# Work Envelope Layout

Within the robotic arm’s work envelope are four gravity-fed ramps (3D printed with stainless steel needle rollers inserted on the ramps’ beds) and a [QR code scanner](https://www.rtscan.net/Code-Readers/fixed-mount-embedded-kiosk-barcode-scanner-rt830c/).  The scanner we selected for the exhibit was designed to be embedded in kiosks and other point-of-sale stations; it is far cheaper than industrial grade scanners from companies like Keyence or Cognex.

The ramps and scanner are attached to lego tiles and these tiles are positioned on a large lego baseplate.  The baseplate is secured to the robot enclosure’s floor with tape.  Dislocation of the baseplate will disrupt the exhibit’s operation.  The positioning of the baseplate is described in the appendix.

# Electronics

Rather than employ computational and communications components typically used in industrial settings ( e.g., a PLC interfacing with the robot arm and the scanner over Ethernet/IP) we opted for less expensive hobbyist-level components:


* an Arduino microcontroller (Arduino Mega 2560 Rev3[^1]) board running software that reads scanner data and orchestrates robot actions  
* a USB Host Shield which attaches to the Arduino and supports a USB interface to the scanner.  
* three 4-channel Optocouplers to convert between the Arduino’s 5V digital I/O signalling and the Fanuc’s 24V digital I/O signalling.  We use two of the 4-channel optocouplers for 5V to 24V signal conversion (arduino to fanuc) and the remaining 4-channel optcoupler for 24V to 5V signal conversion (fanuc to arduino).  The optocouplers, in addition to handling signal conversion, provide electrical isolation between the Fanuc controller and the Arduino.

In addition, we installed two Fanuc peripheral I/O cables with screw terminal blocks to support wiring between the fanuc and the Arduino.  Each of these cables has a male 50-pin Honda connector on one end and a screw terminal block at the other end.  See Appendix for details.  

# Software

The exhibit relies on two software programs:  one running on the Fanuc robot controller and a second running on the Arduino Mega 2560 board. The Fanuc program, which we will refer to as the TP (teach pendant) program, controls the robot’s movements and operation of the gripper.  The Arduino program orchestrates the Fanuc robot’s actions and interfaces with the QR code scanner.  TP program listens for and executes commands it receives from the Arduino.  These commands instruct the robot to:

* pick an unclassified widget from the main feed ramp,   
* pass the unclassified widget across the scanner’s field of view for QR code scanning  
* get scan’s status from the Arduino  
* place a classified widget onto the appropriate “sorted” ramp  
* return a widget from a sorted ramp to the main feed ramp

## Interprocess Communications

The Arduino and TP programs rely on digital I/O signals to communicate with one another.   

All digital signals used in Arduino/Fanuc communications must run through the optocouplers: the 5V Arduino signaling must be converted to 24V for receipt by the Fanuc and the 24V Fanuc signaling must be converted to 5V for receipt by the Arduino.  

The Arduino employs four digital I/O signals to encode its commands:

| Arduino Program Digital Output Signal Name | Arduino Digital I/O Pin | Fanuc Digital Input Signal Name (DI \= digital input) |
| :---- | :---- | :---- |
| CMD\_BIT\_1 | 3 | DI104 |
| CMD\_BIT\_2 | 4 | DI105 |
| CMD\_BIT\_3 | 5 | DI106 |
| CMD\_CODE\_VALID | 2 | DI110 |

Below is the mapping from command code (encoded in three digital signal values) to command:

| CMD\_BIT\_1  | CMD\_BIT\_2  | CMD\_BIT\_3 | Arduino to Fanuc Command |
| :---- | :---- | :---- | :---- |
| LOW | LOW | LOW | issue\_clear\_cmd |
| HIGH | LOW | LOW | issue\_sort\_cmd |
| LOW | HIGH | LOW | issue\_pick\_cmd |
| HIGH | HIGH | LOW | issue\_scan\_cmd |
| LOW | LOW | HIGH | issue\_get\_scan\_status\_cmd |
| HIGH | LOW | HIGH | issue\_place\_cmd |
| LOW | HIGH | HIGH | issue\_return\_cmd |

The Arduino software is also responsible for receiving the QR code scans from the scanner and communicating them back to the TP program.  It relies on three digital I/O signals for communicating a scanned widget’s class ID back to the TP program:

| Arduino Program Digital Output Signal Name | Arduino Digital I/O Pin | Fanuc Digital Input Signal Name (DI \= digital input) |
| :---- | :---- | :---- |
| WIDGET\_ID\_BIT\_1 | 7 | DI108 |
| WIDGET\_ID\_BIT\_2 | 8 | DI109 |
| WIDGET\_ID\_VALID | 6 | DI107 |

In order to keep the TP and Arduino programs synchronized, receipt of all Arduino-to-Fanuc commands and Arduino-to-Fanuc widget identifiers are explicitly acknowledged by the Fanuc through a single digital output signal:

| Fanuc Digital Output Signal Name (DO \= digital output) | Arduino Digital Input Pin Name | Arduino Digital Input Signal Name |
| :---- | :---- | :---- |
| DO115 | 23 | FANUC\_ACK |

# 

# Appendix

## Design Decisions

### QR Code Scanner

While our Fanuc includes a robotic vision system *(*Fanuc *i*RVision), that system does not support the reading of QR or bar codes, and previous attempts to use the vision system failed. For this reason, we chose to use QR codes to identify widget classes and scan the widgets with a third party scanner.  For the third party scanner, we did not select an industrial grade scanner (e.g. from Keyence or Cognex).  These would have been far too expensive (\$2K or more).  Instead we selected an inexpensive scanner (\$65) from a Chinese firm, RTScan (https\://www\.rtscan.net/Code-Readers/fixed-mount-embedded-kiosk-barcode-scanner-rt830c/). 

### Microcontroller Unit

Another design decision we needed to make was whether to employ a PLC for interfacing the scanner with the robot controller.  Once again, this would have proved prohibitively expensive, requiring us to purchase both a small PLC and a Fanuc Ethernet/IP interface.  Our Fanuc did not come with an installed Ethernet/IP adapter; instead it came with a simple peripheral device control interface that exposes wired connections for the 24V digital I/O signals. Hence, our decision to forgo the PLC and work directly with the Fanuc’s peripheral I/O signals using an inexpensive Arduino microcontroller.

## Baseplate Positioning

To be provided.

## 

## Fanuc Peripheral I/O Cable

The Fanuc controller’s I/O board has two high-density 50-pin connectors, CRMA58 and CRMA59.   These are used to interface the robot controller with external devices like PLCs, sensors, and valves.  We use these connectors to interface the robot controller with the Arduino.  To make these connectors accessible to the optocouplers and Arduino, we installed two Fanuc Peripheral I/O cables (see [https\://www\.industrialrobotcables.com/io-bo-m.html](https://www.industrialrobotcables.com/io-bo-m.html)), each with a male 50-pin Honda connector at one end and a screw terminal block at the other end.  

## Wiring Diagram

[![Wiring diagram](../hardware/wiring/wiring-schematic.svg)](../hardware/wiring/wiring-schematic.svg)

## Arduino Software

The Arduino sketch is in arduino/widget\_sort/widget\_sort.ino.

## Fanuc Code

The TP Programs are in fanuc/ as .LS listings; the driver is CB\_E2.

[^1]:  We used an Arduino Mega rather than the Arduino Uno because we needed the larger number of digital i/o pins supported by the Mega.  The Uno board could not accommodate the 7 Digital I/O pins used in the application;  while the Uno board has 14 digital I/O pins, pins 0 and 1 are used for serial communications, and the USB host shield uses digital pins 10-13 for SPI (serial peripheral interface) communications with the scanner.  The host shield also uses pins 7 and 9 for its interrupt and reset functions.  I actually use pin 7 to represent WIDGIT\_ID\_BIT\_1, but it doesn’t seem to cause any issues, yet\!

