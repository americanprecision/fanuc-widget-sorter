/PROG  CB_E2_SCAN
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 606;
CREATE		= DATE 24-12-27  TIME 11:24:20;
MODIFIED	= DATE 26-10-02  TIME 11:08:04;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 6;
MEMORY_SIZE	= 962;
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
   1:  !init for scan ;
   2:  CALL CB_E2_UF_SCANNER    ;
   3:J P[1] 15% FINE Tool_Offset,PR[7]    ;
   4:L P[1] 100mm/sec CNT0 Tool_Offset,PR[8]    ;
   5:L P[1] 80mm/sec CNT0 Tool_Offset,PR[9]    ;
   6:L P[2] 100mm/sec FINE    ;
/POS
P[1:""]{
   GP1:
	UF : 9, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =      .020  mm,	Y =     -.017  mm,	Z =     -.018  mm,
	W =   178.899 deg,	P =      .609 deg,	R =    89.896 deg
};
P[2]{
   GP1:
	UF : 9, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =     -.757  mm,	Y =  -144.336  mm,	Z =    39.943  mm,
	W =   178.900 deg,	P =      .614 deg,	R =    89.893 deg
};
/END
