/PROG  CB_E2_PICK_FEED
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 617;
CREATE		= DATE 24-08-15  TIME 10:22:08;
MODIFIED	= DATE 26-09-30  TIME 15:16:36;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 8;
MEMORY_SIZE	= 997;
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
   3:  CALL CB_UNGRIP    ;
   4:J P[3] 15% FINE Tool_Offset,PR[2]    ;
   5:L P[3] 100mm/sec FINE    ;
   6:  CALL CB_GRIP    ;
   7:  CALL CB_E2_PAYLOAD_FULL    ;
   8:L P[3] 100mm/sec FINE Tool_Offset,PR[2]    ;
/POS
P[3]{
   GP1:
	UF : 5, UT : 1,		CONFIG : 'N U T, 0, 0, 0',
	X =     -.014  mm,	Y =      .019  mm,	Z =      .008  mm,
	W =    -1.066 deg,	P =     -.303 deg,	R =     -.579 deg
};
/END
