       IDENTIFICATION DIVISION.
       PROGRAM-ID. LAYOUT.
      * Storage layout corner cases, checked against cobc by
      * tools/layout_probe.py.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CUST-FILE ASSIGN TO "cust.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD CUST-FILE.
       01 CF-LINE           PIC X(80).
       01 CF-HEAD.
          05 CF-TYPE        PIC X.
          05 CF-COUNT       PIC 9(5) COMP-3.
       WORKING-STORAGE SECTION.
           COPY CUSTREC REPLACING ==:P:== BY ==CUST==.
           COPY CUSTREC REPLACING ==:P:== BY ==PREV==.
       01 BIN-SIZES.
          05 B1  PIC 9      COMP.
          05 B2  PIC S99    COMP.
          05 B3  PIC 999    COMP.
          05 B4  PIC S9(4)  COMP.
          05 B5  PIC 9(5)   COMP.
          05 B6  PIC S9(6)  COMP.
          05 B7  PIC 9(7)   COMP.
          05 B9  PIC S9(9)  COMP.
          05 B10 PIC 9(10)  COMP.
          05 B12 PIC S9(12) COMP.
          05 B15 PIC 9(15)  BINARY.
          05 B18 PIC S9(18) COMP-4.
          05 N3  PIC 9(3)   COMP-5.
          05 N7  PIC S9(7)  COMP-5.
       01 PACKED-SIZES.
          05 P1  PIC 9      COMP-3.
          05 P2  PIC S99    COMP-3.
          05 P4  PIC 9(4)   PACKED-DECIMAL.
          05 P9  PIC S9(7)V99 COMP-3.
          05 P18 PIC S9(18) COMP-3.
          05 U4  PIC 9(4)   COMP-6.
          05 U5  PIC 9(5)   COMP-6.
       01 SIGNS.
          05 S1  PIC S9(5).
          05 S2  PIC S9(5) SIGN LEADING.
          05 S3  PIC S9(5) SIGN LEADING SEPARATE.
          05 S4  PIC S9(5) SIGN TRAILING SEPARATE CHARACTER.
          05 S5  PIC SVPP99.
          05 S6  PIC 9(3)PP.
       01 INHERIT USAGE COMP-3.
          05 I1  PIC S9(5).
          05 I2  PIC 9(4).
          05 IG.
             10 I3 PIC 9(6).
       01 OTHER-USAGES.
          05 F1  COMP-1.
          05 F2  COMP-2.
          05 X1  USAGE INDEX.
          05 X2  USAGE POINTER.
          05 X3  USAGE PROGRAM-POINTER.
          05 BC  BINARY-CHAR.
          05 BS  BINARY-SHORT UNSIGNED.
          05 BL  BINARY-LONG SIGNED.
          05 BD  BINARY-DOUBLE.
          05 NN  PIC N(4).
       01 REDEFS.
          05 R-DATE         PIC 9(8).
          05 R-PARTS REDEFINES R-DATE.
             10 R-YYYY      PIC 9(4).
             10 R-MM        PIC 99.
             10 R-DD        PIC 99.
          05 R-SHORT REDEFINES R-DATE PIC X(3).
          05 R-AFTER        PIC X(2).
          05 R-LONG         PIC X(4).
          05 R-LONGER REDEFINES R-LONG PIC X(2).
          05 R-END          PIC X.
       01 RAW-REDEFS REDEFINES REDEFS PIC X(25).
       01 MATRIX.
          05 M-ROW OCCURS 3 TIMES.
             10 M-LABEL     PIC X(2).
             10 M-CELL OCCURS 4 TIMES.
                15 M-VAL    PIC S9(3) COMP-3.
                15 M-FLAG   PIC X.
             10 M-TOTAL     PIC 9(5) COMP.
       01 WITH-FILLER.
          05 FILLER         PIC X(3).
          05 WF-A           PIC X(2).
          05 FILLER.
             10 WF-B        PIC 99.
          05 WF-C           PIC X.
       01 RENAMED.
          05 RN-A           PIC X(4).
          05 RN-B           PIC 9(3).
          05 RN-C           PIC X(5).
       66 RN-AB RENAMES RN-A THRU RN-B.
       66 RN-BC RENAMES RN-B THROUGH RN-C.
       66 RN-C2 RENAMES RN-C.
       77 LONE              PIC 9(4) COMP.
       01 FLAGS             PIC X.
          88 FLAG-ON        VALUE "Y".
          88 FLAG-OFF       VALUE "N" " ".
       LOCAL-STORAGE SECTION.
       01 LS-REC.
          05 LS-A           PIC X(7).
          05 LS-B           PIC S9(9) COMP-5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO CUST-ID
           SET CUST-HX TO 1
           MOVE 2 TO CUST-MONTH-CNT (CUST-HX)
           PERFORM SHOW-PARA
           STOP RUN.
       SHOW-PARA.
           DISPLAY CUST-NAME OF CUST-REC.
