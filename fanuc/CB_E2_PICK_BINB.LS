/PROG  CB_E2_PICK_BINB
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 613;
CREATE		= DATE 24-09-27  TIME 15:16:40;
MODIFIED	= DATE 26-11-20  TIME 11:24:12;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 8;
MEMORY_SIZE	= 993;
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
   1:  CALL CB_E2_UF_B    ;
   2:  CALL CB_UT_GRIPPER    ;
   3:  CALL CB_UNGRIP    ;
   4:J P[1] 15% FINE Tool_Offset,PR[1]    ;
   5:L P[1] 150mm/sec CNT0    ;
   6:  CALL CB_GRIP    ;
   7:  CALL CB_E2_PAYLOAD_FULL    ;
   8:L P[1] 100mm/sec CNT100 Tool_Offset,PR[1]    ;
/POS
P[1]{
   GP1:
	UF : 6, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =    66.164  mm,	Y =     1.317  mm,	Z =      .323  mm,
	W =   178.831 deg,	P =     2.790 deg,	R =    89.652 deg
};
/END
