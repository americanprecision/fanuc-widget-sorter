/PROG  CB_E2_PRNT_R2
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 704;
CREATE		= DATE 25-07-24  TIME 12:52:34;
MODIFIED	= DATE 25-07-24  TIME 13:03:50;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 33;
MEMORY_SIZE	= 1072;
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
   1:  IF (R[2]=0) THEN ;
   2:  MESSAGE[R[2]=0] ;
   3:  ENDIF ;
   4:  IF (R[2]=1) THEN ;
   5:  MESSAGE[R[2]=1] ;
   6:  ENDIF ;
   7:  IF (R[2]=2) THEN ;
   8:  MESSAGE[R[2]=2] ;
   9:  ENDIF ;
  10:  IF (R[2]=3) THEN ;
  11:  MESSAGE[R[2]=3] ;
  12:  ENDIF ;
  13:  IF (R[2]=4) THEN ;
  14:  MESSAGE[R[2]=4] ;
  15:  ENDIF ;
  16:  IF (R[2]=5) THEN ;
  17:  MESSAGE[R[2]=5] ;
  18:  ENDIF ;
  19:  IF (R[2]=6) THEN ;
  20:  MESSAGE[R[2]=6] ;
  21:  ENDIF ;
  22:  IF (R[2]=7) THEN ;
  23:  MESSAGE[R[2]=7] ;
  24:  ENDIF ;
  25:  IF (R[2]=8) THEN ;
  26:  MESSAGE[R[2]=8] ;
  27:  ENDIF ;
  28:  IF (R[2]=9) THEN ;
  29:  MESSAGE[R[2]=9] ;
  30:  ENDIF ;
  31:  IF (R[2]=10) THEN ;
  32:  MESSAGE[R[2]=10] ;
  33:  ENDIF ;
/POS
/END
