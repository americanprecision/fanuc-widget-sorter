/PROG  CB_E2_PICK_BINA
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 613;
CREATE		= DATE 24-09-27  TIME 15:02:54;
MODIFIED	= DATE 26-10-02  TIME 09:55:18;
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
   1:  CALL CB_E2_UF_A    ;
   2:  CALL CB_UT_GRIPPER    ;
   3:  CALL CB_UNGRIP    ;
   4:J P[2] 15% CNT0 Tool_Offset,PR[1]    ;
   5:J P[2] 15% CNT0    ;
   6:  CALL CB_GRIP    ;
   7:  CALL CB_E2_PAYLOAD_FULL    ;
   8:L P[2] 100mm/sec CNT0 Tool_Offset,PR[1]    ;
/POS
P[2]{
   GP1:
	UF : 6, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =      .021  mm,	Y =      .962  mm,	Z =      .382  mm,
	W =   178.899 deg,	P =     2.752 deg,	R =    89.906 deg
};
/END
