/PROG  CB_E2_PLACE_BINC
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 595;
CREATE		= DATE 24-09-18  TIME 15:43:10;
MODIFIED	= DATE 26-10-02  TIME 10:20:30;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 7;
MEMORY_SIZE	= 971;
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
   1:  CALL CB_E2_UF_C    ;
   2:  CALL CB_UT_GRIPPER    ;
   3:J P[5] 15% FINE Tool_Offset,PR[4]    ;
   4:L P[5] 100mm/sec CNT0    ;
   5:  CALL CB_UNGRIP    ;
   6:  CALL CB_E2_PAYLOAD_EMPTY    ;
   7:L P[5] 100mm/sec CNT0 Tool_Offset,PR[4]    ;
/POS
P[5]{
   GP1:
	UF : 6, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =   129.686  mm,	Y =    66.076  mm,	Z =     1.672  mm,
	W =   178.911 deg,	P =     2.800 deg,	R =    89.904 deg
};
/END
