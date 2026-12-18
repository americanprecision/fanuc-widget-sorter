#include <cdcacm.h>
#include <usbhub.h>

#include "pgmstrings.h"

// Satisfy the IDE, which needs to see the include statment in the ino too.
#ifdef dobogusinclude
#include <spi4teensy3.h>
#endif
#include <SPI.h>

class ACMAsyncOper : public CDCAsyncOper
{
public:
    uint8_t OnInit(ACM *pacm);
};

uint8_t ACMAsyncOper::OnInit(ACM *pacm)
{
    uint8_t rcode;
    // Set DTR = 1 RTS=1
    rcode = pacm->SetControlLineState(3);

    if (rcode)
    {
        ErrorMessage<uint8_t>(PSTR("SetControlLineState"), rcode);
        return rcode;
    }

    LINE_CODING	lc;
    lc.dwDTERate	= 115200;
    lc.bCharFormat	= 0;
    lc.bParityType	= 0;
    lc.bDataBits	= 8;

    rcode = pacm->SetLineCoding(&lc);

    if (rcode)
        ErrorMessage<uint8_t>(PSTR("SetLineCoding"), rcode);

    return rcode;
}

USB     Usb;
ACMAsyncOper  AsyncOper;
ACM           Acm(&Usb, &AsyncOper);

const uint8_t CMD_BIT_1_PIN = 3;
const uint8_t CMD_BIT_2_PIN = 4;
const uint8_t CMD_BIT_3_PIN = 5;
const uint8_t WIDGET_ID_VALID_PIN = 6;
const uint8_t WIDGET_ID_BIT_1_PIN = 7;
const uint8_t WIDGET_ID_BIT_2_PIN = 8;
const uint8_t CMD_CODE_VALID_PIN = 2;

const uint8_t FANUC_ACK_PIN = 23;

const bool SCANNER_TEST = false;
const bool TEST = false;
const bool SKIP_SCAN = false;
const int CHANCE = 50;
const unsigned long LONG_STARTUP_TIMEOUT = 600000; // 10 minutes
const unsigned long REGULAR_TIMEOUT = 60000; // 1 minute?
const unsigned long MOTION_TIMEOUT = 60000; // 1 minute?

const int WIDGET_COUNT = 6;
char widgets[WIDGET_COUNT + 1];

bool myDigitalWrite(uint8_t pin, uint8_t val) {
  digitalWrite(pin, val);
  delay(100);
}

bool simulatedDigitalRead(int chance_percentage, bool expected)
{
  int val = (int)(100.0 * random() / (RAND_MAX + 1.0)) + 1;
  if (val <= chance_percentage) {
    return expected;
   }
  else {
    return !expected;
  }    
}

void waitForFanucAck(bool expected, unsigned long delay_msec, unsigned long timeout_msec, int tag)
{
  unsigned long timer = 0;

  if (TEST) {
    while (simulatedDigitalRead(CHANCE, expected) != expected) {
      delay(delay_msec);
      timer += delay_msec;
      if (timer >= timeout_msec) {
        Serial.print("Timeout Abort!: ");
        Serial.println(tag);
        while (true) {} // do nothing until reset
      }
    }   
  }
  else {

    while (digitalRead(FANUC_ACK_PIN) != expected) {
      //Serial.println(timer);
      delay(delay_msec);
      timer += delay_msec;
      if (timer >= timeout_msec) {
        Serial.print("Timeout Abort!: ");
        Serial.println(tag);
        while (true) {} // do nothing until reset
      }
    }
  }
  return;
}

void issue_clear_cmd()
{
  myDigitalWrite(CMD_BIT_1_PIN, LOW);
  myDigitalWrite(CMD_BIT_2_PIN, LOW);
  myDigitalWrite(CMD_BIT_3_PIN, LOW);
}

void set_cmd_code_valid_pin(uint8_t value)
{
  myDigitalWrite(CMD_CODE_VALID_PIN, value);
}

void issue_sort_cmd()
{
  // cmd code 1
  myDigitalWrite(CMD_BIT_1_PIN, HIGH);
  myDigitalWrite(CMD_BIT_2_PIN, LOW);
  myDigitalWrite(CMD_BIT_3_PIN, LOW);
}

void issue_pick_cmd()
{
  // cmd code 2
  myDigitalWrite(CMD_BIT_1_PIN, LOW);
  myDigitalWrite(CMD_BIT_2_PIN, HIGH);
  myDigitalWrite(CMD_BIT_3_PIN, LOW);
}

void issue_scan_cmd()
{
  // cmd code 3
  myDigitalWrite(CMD_BIT_1_PIN, HIGH);
  myDigitalWrite(CMD_BIT_2_PIN, HIGH);
  myDigitalWrite(CMD_BIT_3_PIN, LOW);
}

void issue_get_scan_status_cmd()
{
  // cmd code 4
  myDigitalWrite(CMD_BIT_1_PIN, LOW);
  myDigitalWrite(CMD_BIT_2_PIN, LOW);
  myDigitalWrite(CMD_BIT_3_PIN, HIGH); 
}

void issue_place_cmd()
{
  // cmd code 5
  myDigitalWrite(CMD_BIT_1_PIN, HIGH);
  myDigitalWrite(CMD_BIT_2_PIN, LOW);
  myDigitalWrite(CMD_BIT_3_PIN, HIGH);
} 

void issue_return_cmd()
{
  // cmd code 6
  myDigitalWrite(CMD_BIT_1_PIN, LOW);
  myDigitalWrite(CMD_BIT_2_PIN, HIGH);
  myDigitalWrite(CMD_BIT_3_PIN, HIGH);
  //delay(1000);
}

void init_widget_array(char array[], int length)
{
  for (int i = 0, j = 0; i < length; i += 2, j++)
  {
    array[i] = 'A' + j;
    array[i+1] = 'A' + j;
  }
  array[length] = 0;
  Serial.println(array);
}

void shuffle_widget_array(char array[], int length)
{
  for (int i = 0; i < length; i++)
  {
    int swap_index = random(length);
    char temp = array[i];
    array[i] = array[swap_index];
    array[swap_index] = temp;

  }
  Serial.print("Shuffled widgets array: ");
  Serial.println(array);
}

bool set_item_id(uint8_t widget_scan)
{
  //Serial.println("set_item_id");
  //Serial.print("widget scan: ");
  //Serial.print((char) widget_scan);
  //Serial.println(widget_scan);
  char widget_char = (char) widget_scan;
  if (widget_char == 'A') {
    //Serial.println("scanned A");
    myDigitalWrite(WIDGET_ID_BIT_1_PIN, LOW);
    myDigitalWrite(WIDGET_ID_BIT_2_PIN, HIGH);    
  }
  else if (widget_char == 'B') {
    //Serial.println("scanned B");
    myDigitalWrite(WIDGET_ID_BIT_1_PIN, HIGH);
    myDigitalWrite(WIDGET_ID_BIT_2_PIN, LOW);       
  }
  else if (widget_scan == 'C') {
    //Serial.println("scanned C");
    myDigitalWrite(WIDGET_ID_BIT_1_PIN, HIGH);
    myDigitalWrite(WIDGET_ID_BIT_2_PIN, HIGH);
  }  
  else {
    //Serial.println("scanned null");
    myDigitalWrite(WIDGET_ID_BIT_1_PIN, LOW);
    myDigitalWrite(WIDGET_ID_BIT_2_PIN, LOW);      
    return false;
  }
  return true;
}

void clear_item_id()
{
  Serial.println("clear_item_id");
  set_item_id('0');
}

uint8_t readQRCode(int picked_count) 
{
  //Serial.println("in readQRCode2");

  if (SKIP_SCAN) {
    return widgets[picked_count];
  }

  /*
  while (!Acm.isReady()) {

    Serial.print("r");
    Usb.Task();
    delay(1000);
  }
  Serial.println();
  */

  /* buffer size must be greater or equal to max.packet size */
  /* it it set to 64 (largest possible max.packet size) here, */
  /* can be tuned down for particular endpoint */
  uint8_t rcode;
  uint8_t  buf[64];
  uint16_t rcvd = 64;
  rcode = Acm.RcvData(&rcvd, buf);
  if (rcode && rcode != hrNAK) {
    ErrorMessage<uint8_t>(PSTR("Ret"), rcode);
  }

  if (rcvd) { //more than zero bytes received
    /*
    for(uint16_t i=0; i < rcvd; i++ ) {
      Serial.print((char)buf[i]); //printing on the screen
    }
    Serial.println();
    */
    return buf[0];
  }
  else {
    return 0;
  }
}

void flushAcm() 
{
  /*
  while (!Acm.isReady()) {
    Serial.print("F");
    Usb.Task();
    delay(1000);
  }
  Serial.println();
  */

  uint8_t  buf[64];
  uint16_t rcvd = 64;
  Serial.print("flushAcm: ");

  while (rcvd != 0) {

    rcvd = 64;
    Acm.RcvData(&rcvd, buf);

    //Serial.print(rcvd);
    if (rcvd < 64) {
      for(uint16_t i=0; i < rcvd; i++ ) {
        Serial.print((char)buf[i]); //printing on the screen
      }
      Serial.println();
      delay(100);  // delay apparently needed by scanner or serial interface
    }
    else {
      /*
      if (Usb.Init() == -1) {
        Serial.println("OSCOKIRQ failed to assert");
      }
      while (!Acm.isReady()) {
        Serial.print("f");
        Usb.Task();
        delay(1000);
      }
      delay( 100 ); 
      */   
      break;  
    }
  }
  Serial.println("exit flushAcm");
}

void setup()
{
  Serial.begin( 115200 );
#if !defined(__MIPSEL__)
  while (!Serial); // Wait for serial port to connect - used on Leonardo, Teensy and other boards with built-in USB CDC serial connection
#endif
  Serial.println("Start");
/*

  if (Usb.Init() == -1) {
    Serial.println("OSCOKIRQ failed to assert");
  }

  while (!Acm.isReady()) {
    Serial.print("s");
    Usb.Task();
    delay(1000);
  }

  delay( 200 );

*/

  pinMode(CMD_BIT_1_PIN, OUTPUT);
  pinMode(CMD_BIT_2_PIN, OUTPUT);
  pinMode(CMD_BIT_3_PIN, OUTPUT);
  pinMode(WIDGET_ID_VALID_PIN, OUTPUT);
  pinMode(WIDGET_ID_BIT_1_PIN, OUTPUT);
  pinMode(WIDGET_ID_BIT_2_PIN, OUTPUT);
  pinMode(CMD_CODE_VALID_PIN, OUTPUT);

  if (!TEST) {
    pinMode(FANUC_ACK_PIN, INPUT);
  }
  
  issue_clear_cmd();
  digitalWrite(WIDGET_ID_VALID_PIN, LOW);
  digitalWrite(WIDGET_ID_BIT_1_PIN, LOW);
  digitalWrite(WIDGET_ID_BIT_2_PIN, LOW);
  digitalWrite(CMD_CODE_VALID_PIN, LOW);

  randomSeed(analogRead(0));
  init_widget_array(widgets, WIDGET_COUNT);
  
}

void loop()
{
  //Serial.println("Main Loop Beginning (code date 8/28/25)");
  Serial.println("main loop start");

  if (Usb.Init() == -1) {
    Serial.println("OSCOKIRQ failed to assert");
  }

  while (!Acm.isReady()) {
    Serial.print("l");
    Usb.Task();
    delay(1000);
  }

  delay( 200 );

  issue_clear_cmd();
  digitalWrite(WIDGET_ID_VALID_PIN, LOW);
  digitalWrite(WIDGET_ID_BIT_1_PIN, LOW);
  digitalWrite(WIDGET_ID_BIT_2_PIN, LOW);
  digitalWrite(CMD_CODE_VALID_PIN, LOW);

  if (!SCANNER_TEST) {

    int picked_count = 0;
    while (picked_count < WIDGET_COUNT) {

      //Serial.print("picked count = ");
      //Serial.println(picked_count);
      /* instruct fanuc to start sort operation */
      issue_sort_cmd();
      set_cmd_code_valid_pin(HIGH);
      // long timeout to accommodate waiting for TP launch
      waitForFanucAck(HIGH, 100, LONG_STARTUP_TIMEOUT, 1);
      set_cmd_code_valid_pin(LOW);
      waitForFanucAck(LOW, 100, REGULAR_TIMEOUT, 2);
      //Serial.println("fanuc received sort instruction");

      /* instruct fanuc to pick widget for sort */
      /* fanuc will ack when widget is picked and in position for scan */

      issue_pick_cmd();
      set_cmd_code_valid_pin(HIGH);
      // delay and timeout intervals longer due to fanuc motion
      // giving fanuc up to a minute to pick widget from main feed
      waitForFanucAck(HIGH, 100, REGULAR_TIMEOUT, 3);
      set_cmd_code_valid_pin(LOW);
      waitForFanucAck(LOW, 100, MOTION_TIMEOUT, 4);      
      //Serial.println("completed pick widget for sort instruction");

      myDigitalWrite(WIDGET_ID_VALID_PIN, LOW);

      bool scan_success = false;
      while (!scan_success) {
        /*
        if (picked_count == 0) {
          if (Usb.Init() == -1) {
            Serial.println("OSCOKIRQ failed to assert");
          }
          while (!Acm.isReady()) {
            Serial.print("l");
            Usb.Task();
            delay(1000);
          }
          delay( 200 );
          //flushAcm();
        }
        */
        issue_scan_cmd();
        set_cmd_code_valid_pin(HIGH);
        waitForFanucAck(HIGH, 100, REGULAR_TIMEOUT, 5);
        set_cmd_code_valid_pin(LOW);
        waitForFanucAck(LOW, 100, MOTION_TIMEOUT, 6);
        //Serial.println("scan command complete");

        if (TEST && ! SKIP_SCAN) {
          Serial.println("scan qr code!");
          delay(5000);
        }


        char qr_char = readQRCode(picked_count);
        //Serial.print("return from readQRCode:");
        //Serial.println(qr_char);
        if (set_item_id(qr_char)) {
          Serial.println("scan successful");
          myDigitalWrite(WIDGET_ID_VALID_PIN, HIGH);
          picked_count++;
          scan_success = true;
        }
        else {
          Serial.println("scan failure");
        }

        issue_get_scan_status_cmd();
        set_cmd_code_valid_pin(HIGH);
        waitForFanucAck(HIGH, 100, REGULAR_TIMEOUT, 7);
        set_cmd_code_valid_pin(LOW);
        waitForFanucAck(LOW, 100, REGULAR_TIMEOUT, 8);

        flushAcm();

      }

      issue_place_cmd();
      set_cmd_code_valid_pin(HIGH);
      waitForFanucAck(HIGH, 100, MOTION_TIMEOUT, 9);
      set_cmd_code_valid_pin(LOW);
      waitForFanucAck(LOW, 100, REGULAR_TIMEOUT, 10);
      myDigitalWrite(WIDGET_ID_VALID_PIN, LOW);
      //Serial.println("widget sorted");
    }

    // return all the widgets, in a random order
    //Serial.println("returning widgets to main conveyor");
    shuffle_widget_array(widgets, WIDGET_COUNT);

    for (int return_count = 0; return_count < WIDGET_COUNT; return_count++)
    {
      /* instruct fanuc to return widget to main conveyor */
      set_item_id(widgets[return_count]);
      myDigitalWrite(WIDGET_ID_VALID_PIN, HIGH);
      issue_return_cmd();
      set_cmd_code_valid_pin(HIGH);
      waitForFanucAck(HIGH, 1000, REGULAR_TIMEOUT, 11);

      set_cmd_code_valid_pin(LOW);
      waitForFanucAck(LOW, 100, MOTION_TIMEOUT, 12);
      myDigitalWrite(WIDGET_ID_VALID_PIN, LOW);
      flushAcm(); //if unintended read?
    }

  } //true or false
  
  if (SCANNER_TEST) {

    //Serial.println("test scanner");
    Usb.Task();
    Serial.println("scan...");
    delay(10000);
    Serial.println("read...");
    char qr_char = readQRCode(0);
    Serial.print("return from readQRCode:");
    Serial.println(qr_char);
    if (set_item_id(qr_char)) {
      Serial.println("scan successful");
    }
    else {
      Serial.println("scan failure");
    }

    flushAcm();

  } // true or false
}


