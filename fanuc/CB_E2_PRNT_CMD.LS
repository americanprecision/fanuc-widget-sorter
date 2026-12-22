/PROG  CB_E2_PRNT_CMD
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 614;
CREATE		= DATE 25-07-24  TIME 11:43:34;
MODIFIED	= DATE 25-07-24  TIME 11:56:16;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 27;
MEMORY_SIZE	= 878;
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
   1:  IF (R[3]=0) THEN ;
   2:  MESSAGE[cmd=clear(0)] ;
   3:  ENDIF ;
   4:  IF (R[3]=1) THEN ;
   5:  MESSAGE[cmd=sort(1)] ;
   6:  ENDIF ;
   7:  IF (R[3]=2) THEN ;
   8:  MESSAGE[cmd=pick(2)] ;
   9:  ENDIF ;
  10:  IF (R[3]=3) THEN ;
  11:  MESSAGE[cmd=scan(3)] ;
  12:  ENDIF ;
  13:  IF (R[3]=4) THEN ;
  14:  MESSAGE[cmd=getscan(4)] ;
  15:  ENDIF ;
  16:  IF (R[3]=5) THEN ;
  17:  MESSAGE[cmd=place(5)] ;
  18:  ENDIF ;
  19:  IF (R[3]=6) THEN ;
  20:  MESSAGE[cmd=return(6)] ;
  21:  ENDIF ;
  22:  IF (R[3]=7) THEN ;
  23:  MESSAGE[cmd=bad(7)] ;
  24:  ENDIF ;
  25:   ;
  26:   ;
  27:   ;
/POS
/END
