/PROG  CB_E2_PLACE_FEED
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 599;
CREATE		= DATE 24-09-27  TIME 11:25:04;
MODIFIED	= DATE 26-10-02  TIME 12:34:12;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 7;
MEMORY_SIZE	= 975;
PROTECT		= READ_WRITE;
TCD:  STACK_SIZE	= 0,
      TASK_PRIORITY	= 50,
      TIME_SLICE	= 0,
      BUSY_LAMP_OFF	= 0,
      ABORT_REQUEST	= 0,
      PAUSE_REQUEST	= 0;
DEFAULT_GROUP	= 1,*,*,*,*;
CONTROL_CODE	= 00000000 00000000;
/APPL
/MN
   1:  CALL CB_E2_UF_FEED    ;
   2:  CALL CB_UT_GRIPPER    ;
   3:J P[2] 15% FINE Tool_Offset,PR[3]    ;
   4:L P[2] 100mm/sec CNT0    ;
   5:  CALL CB_UNGRIP    ;
   6:  CALL CB_E2_PAYLOAD_EMPTY    ;
   7:L P[2] 100mm/sec CNT0 Tool_Offset,PR[3]    ;
/POS
P[2]{
   GP1:
	UF : 5, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   134.658  mm,	Y =    -2.430  mm,	Z =    -2.073  mm,
	W =    -1.105 deg,	P =     -.435 deg,	R =     -.608 deg
};
/END
