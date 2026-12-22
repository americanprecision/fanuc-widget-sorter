/PROG  CB_E2_WAIT_CMD
/ATTR
OWNER		= MNEDITOR;
COMMENT		= "";
PROG_SIZE	= 1100;
CREATE		= DATE 25-01-31  TIME 13:04:04;
MODIFIED	= DATE 25-07-24  TIME 13:53:48;
FILE_NAME	= ;
VERSION		= 0;
LINE_COUNT	= 54;
MEMORY_SIZE	= 1516;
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
   1:  WAIT   1.00(sec) ;
   2:  WAIT DI[110:ON ]=ON TIMEOUT,LBL[501] ;
   3:  R[3]=0    ;
   4:  IF (DI[104:OFF]=ON) THEN ;
   5:  R[3]=R[3]+1    ;
   6:  ENDIF ;
   7:  IF (DI[105:ON ]=ON) THEN ;
   8:  R[3]=R[3]+2    ;
   9:  ENDIF ;
  10:  IF (DI[106:OFF]=ON) THEN ;
  11:  R[3]=R[3]+4    ;
  12:  ENDIF ;
  13:  END ;
  14:   ;
  15:  LBL[501] ;
  16:  IF (R[2]=0) THEN ;
  17:  MESSAGE[wait cmd TO 0] ;
  18:  ENDIF ;
  19:  IF (R[2]=1) THEN ;
  20:  MESSAGE[wait cmd TO 1] ;
  21:  ENDIF ;
  22:  IF (R[2]=2) THEN ;
  23:  MESSAGE[wait cmd TO 2] ;
  24:  ENDIF ;
  25:  IF (R[2]=3) THEN ;
  26:  MESSAGE[wait cmd TO 3] ;
  27:  ENDIF ;
  28:  IF (R[2]=4) THEN ;
  29:  MESSAGE[wait cmd TO 4] ;
  30:  ENDIF ;
  31:  IF (R[2]=5) THEN ;
  32:  MESSAGE[wait cmd TO 5] ;
  33:  ENDIF ;
  34:  IF (R[2]=6) THEN ;
  35:  MESSAGE[wait cmd TO 6] ;
  36:  ENDIF ;
  37:  IF (R[2]=7) THEN ;
  38:  MESSAGE[wait cmd TO 7] ;
  39:  ENDIF ;
  40:  IF (R[2]=8) THEN ;
  41:  MESSAGE[wait cmd TO 8] ;
  42:  ENDIF ;
  43:  IF (R[2]=9) THEN ;
  44:  MESSAGE[wait cmd TO 9] ;
  45:  ENDIF ;
  46:  IF (R[2]=10) THEN ;
  47:  MESSAGE[wait cmd TO 10] ;
  48:  ENDIF ;
  49:   ;
  50:  IF (R[2]>10) THEN ;
  51:  MESSAGE[wait cmd invalid r2] ;
  52:  ENDIF ;
  53:   ;
  54:  END ;
/POS
/END
