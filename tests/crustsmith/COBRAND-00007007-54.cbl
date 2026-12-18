       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007007-54.
      *> crustsmith seed=7007
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WS-FIL-MCY93 ASSIGN TO "COBRAND-00007007-54.DAT".
           SELECT WS-SRT-TWY76 ASSIGN TO "COBRAND-00007007-54S.SRT".
           SELECT WS-SIN-EBU43 ASSIGN TO "COBRAND-00007007-54IN.DAT".
           SELECT WS-SOU-VRA41 ASSIGN TO "COBRAND-00007007-54OUT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD WS-FIL-MCY93.
       01 WS-REC-MJC10 PIC X(26).
       SD WS-SRT-TWY76.
       01 WS-SRCD-AKD37 PIC X(20).
       FD WS-SIN-EBU43.
       01 WS-SRIN-PVV6 PIC X(20).
       FD WS-SOU-VRA41.
       01 WS-SROUT-GRY20 PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-NUM-LQX1 PIC 9(6)V9 VALUE 258746.5.
       01 WS-NUM-ZUQ25 PIC 9(2) VALUE 12.
               88 WS-CND-NRN99 VALUE 9 THRU 10.
       01 WS-NUM-VLF42 PIC S9(5) VALUE -42448.
               88 WS-CND-VYC33 VALUE 0 THRU 6.
       01 WS-NUM-DPN41 PIC S9(2) VALUE -57.
       01 WS-NUM-ALY96 BINARY-CHAR VALUE 85.
       01 WS-CTR-YTH97 PIC 9(5) VALUE 0.
       01 WS-CTR-KAQ9 PIC 9(5) VALUE 0.
       01 WS-CTR-AFH50 PIC 9(5) VALUE 0.
       01 WS-CTR-AWP97 PIC 9(5) VALUE 0.
       01 WS-CTR-ZHW30 PIC 9(5) VALUE 0.
       01 WS-TXT-SBB82 PIC X(20) VALUE SPACE.
       01 WS-TXT-HZS13 PIC X(12) VALUE QUOTE.
       01 WS-TXT-CFH21 PIC X(10) VALUE "AMOUNT".
       01 WS-TXT-JMJ95 PIC X(15) VALUE "QTY".
       01 WS-GRP-GAJ29.
               05 WS-ARR-WNE2-ITEM PIC 99 OCCURS 4 TIMES.
       01 WS-SUB-PWZ65 PIC 9(3) VALUE 0.
       01 WS-GRP-RBT71.
               05 WS-ARR-BCS23-ITEM PIC 9(6) OCCURS 9 TIMES.
       01 WS-SUB-ATD58 PIC 9(3) VALUE 0.
       01 WS-GRP-NBY18.
               05 WS-ROW-ZYC59 OCCURS 7 TIMES.
                  10 WS-ARR-TEV45-ITEM PIC S9(4).
                  10 FILLER PIC X(2).
       01 WS-SUB-WQK17 PIC 9(3) VALUE 0.
       01 WS-GRP-YCZ25.
               05 WS-NUM-EVN45 PIC 9(7) VALUE 7440641.
               05 WS-RED-BLC94 REDEFINES WS-NUM-EVN45 PIC X(7).
       01 WS-REC-QNL49.
               05 WS-TXT-HSP26 PIC X(6) VALUE SPACE.
               05 WS-NUM-FRW88 PIC 9(3) VALUE 473.
       01 WS-REC-XAT30 VALUE ZEROES.
               05 WS-TXT-EAX28 PIC X(6).
               05 WS-NUM-MEH92 PIC 9(3).
       01 WS-OVL-BMC66 REDEFINES WS-REC-XAT30.
               05 WS-OVX-YDU73 PIC X(9).
       01 WS-EOF-NPH76 PIC 9 VALUE 0.
       PROCEDURE DIVISION.
            COMPUTE WS-NUM-LQX1 = WS-NUM-ALY96.
        *> smoke test
            MOVE WS-NUM-ZUQ25 TO WS-NUM-ALY96.
            IF WS-TXT-JMJ95 = "TRAILER" AND WS-CND-VYC33
                DIVIDE WS-NUM-ZUQ25 BY 628 GIVING WS-NUM-FRW88
                ELSE
                SUBTRACT WS-NUM-ZUQ25 FROM WS-NUM-FRW88
            END-IF
        *> boundary test
            UNSTRING WS-TXT-SBB82 DELIMITED BY SPACE
                   INTO WS-TXT-EAX28 WS-TXT-SBB82 WS-OVX-YDU73
                           WS-TXT-CFH21
            END-UNSTRING
            PERFORM UNTIL WS-CTR-YTH97 > 4
                DISPLAY "CODE" WS-NUM-ALY96
                PERFORM VARYING WS-SUB-PWZ65 FROM 1 BY 1 UNTIL
                        WS-SUB-PWZ65 > 4
                    INSPECT WS-TXT-HSP26 TALLYING WS-NUM-DPN41 FOR ALL
                            "4"
                    EVALUATE WS-NUM-MEH92
                        WHEN 3364
                            DISPLAY 384 4259
                        WHEN 4
                            MOVE "TRAILER" TO WS-TXT-JMJ95
                        WHEN OTHER
                            MOVE WS-TXT-CFH21 TO WS-TXT-HSP26
                    END-EVALUATE
                    OPEN OUTPUT WS-SIN-EBU43
                    MOVE "PRICE" TO WS-SRIN-PVV6
                    WRITE WS-SRIN-PVV6
                    MOVE "ACCOUNT" TO WS-SRIN-PVV6
                    WRITE WS-SRIN-PVV6
                    MOVE "PARTS" TO WS-SRIN-PVV6
                    WRITE WS-SRIN-PVV6
                    CLOSE WS-SIN-EBU43
                    SORT WS-SRT-TWY76 ASCENDING KEY WS-SRCD-AKD37 USING
                            WS-SIN-EBU43 GIVING WS-SOU-VRA41
                END-PERFORM
                PERFORM UNTIL WS-CTR-KAQ9 > 4
                    DISPLAY WS-NUM-VLF42
                    OPEN OUTPUT WS-FIL-MCY93
                    MOVE "CUSTOMER" TO WS-REC-MJC10
                    WRITE WS-REC-MJC10
                    CLOSE WS-FIL-MCY93
                    OPEN INPUT WS-FIL-MCY93
                    MOVE 0 TO WS-EOF-NPH76
                    READ WS-FIL-MCY93
                        AT END MOVE 1 TO WS-EOF-NPH76
                    END-READ
                    IF WS-EOF-NPH76 = 0
                        DISPLAY "REC: " WS-REC-MJC10
                    END-IF
                    CLOSE WS-FIL-MCY93
                    CALL "COBRAND-00007007-54-SUB" USING WS-NUM-DPN41
                            WS-TXT-SBB82
                    ADD 1 TO WS-CTR-KAQ9
                END-PERFORM
                ADD 1 TO WS-CTR-YTH97
            END-PERFORM
            OPEN OUTPUT WS-FIL-MCY93.
            MOVE "COUNT" TO WS-REC-MJC10.
            WRITE WS-REC-MJC10.
            CLOSE WS-FIL-MCY93.
            OPEN INPUT WS-FIL-MCY93.
            MOVE 0 TO WS-EOF-NPH76.
            READ WS-FIL-MCY93
                AT END MOVE 1 TO WS-EOF-NPH76
            END-READ
            IF WS-EOF-NPH76 = 0
                DISPLAY "REC: " WS-REC-MJC10
            END-IF
            CLOSE WS-FIL-MCY93.
            MOVE WS-REC-QNL49 TO WS-REC-XAT30.
            PERFORM P02-LOGIC.
            COMPUTE WS-NUM-VLF42 = WS-NUM-EVN45 * 8778 - WS-NUM-ALY96 -
                    WS-NUM-ALY96.
        P01-LOGIC.
            MOVE WS-NUM-EVN45 TO WS-NUM-FRW88.
            IF WS-NUM-LQX1 IS EQUAL TO WS-NUM-FRW88 AND WS-NUM-MEH92 >
                    3700
                UNSTRING WS-TXT-JMJ95 DELIMITED BY SPACE
                       INTO WS-TXT-HSP26 WS-TXT-SBB82 WS-RED-BLC94
                               WS-TXT-HZS13
                END-UNSTRING
            END-IF
            PERFORM VARYING WS-SUB-ATD58 FROM 1 BY 2 UNTIL WS-SUB-ATD58
                    > 9
                MULTIPLY WS-NUM-LQX1 BY WS-NUM-ALY96
                DISPLAY "PAYMENT" 0
            END-PERFORM
            PERFORM UNTIL WS-CTR-AFH50 > 9
                SET WS-CND-VYC33 TO TRUE
                EVALUATE WS-CTR-AFH50
                    WHEN 7
                        DISPLAY WS-NUM-LQX1 WS-TXT-EAX28
                    WHEN 75
                        DISPLAY 5360
                    WHEN 6372
                        ADD 328 TO WS-NUM-EVN45
                    WHEN OTHER
                        MOVE WS-TXT-HZS13 TO WS-TXT-SBB82
                END-EVALUATE
                OPEN OUTPUT WS-SIN-EBU43
                MOVE "QTY" TO WS-SRIN-PVV6
                WRITE WS-SRIN-PVV6
                MOVE "FLAG" TO WS-SRIN-PVV6
                WRITE WS-SRIN-PVV6
                MOVE "REPORT" TO WS-SRIN-PVV6
                WRITE WS-SRIN-PVV6
                MOVE "BATCH" TO WS-SRIN-PVV6
                WRITE WS-SRIN-PVV6
                CLOSE WS-SIN-EBU43
                SORT WS-SRT-TWY76 ASCENDING KEY WS-SRCD-AKD37 USING
                        WS-SIN-EBU43 GIVING WS-SOU-VRA41
                ADD 1 TO WS-CTR-AFH50
            END-PERFORM.
        *> fuzz surface
        P02-LOGIC.
            OPEN OUTPUT WS-FIL-MCY93.
            MOVE "PAYMENT" TO WS-REC-MJC10.
            WRITE WS-REC-MJC10.
            CLOSE WS-FIL-MCY93.
            OPEN INPUT WS-FIL-MCY93.
            MOVE 0 TO WS-EOF-NPH76.
            READ WS-FIL-MCY93
                AT END MOVE 1 TO WS-EOF-NPH76
            END-READ
            IF WS-EOF-NPH76 = 0
                DISPLAY "REC: " WS-REC-MJC10
            END-IF
            CLOSE WS-FIL-MCY93.
            IF WS-NUM-DPN41 < 4
                IF WS-CTR-AFH50 IS EQUAL TO 80
                    MOVE "TOTAL" TO WS-TXT-EAX28
                    STRING WS-TXT-SBB82 DELIMITED BY SIZE
                           "INVOICE" DELIMITED BY SIZE
                           INTO WS-TXT-JMJ95
                    END-STRING
                END-IF
                PERFORM VARYING WS-SUB-WQK17 FROM 1 BY 1 UNTIL
                        WS-SUB-WQK17 > 7
                    MOVE "PARTS" TO WS-OVX-YDU73
                    PERFORM UNTIL WS-CTR-AWP97 > 9
                        COMPUTE WS-NUM-DPN41 =
                                WS-ARR-TEV45-ITEM(WS-SUB-WQK17) / 78
                        ADD 1 TO WS-CTR-AWP97
                    END-PERFORM
                END-PERFORM
            END-IF.
        P03-LOGIC.
            PERFORM UNTIL WS-CTR-ZHW30 > 7
                MOVE WS-NUM-VLF42 TO WS-NUM-DPN41
                ADD 1 TO WS-CTR-ZHW30
            END-PERFORM
            IF WS-CTR-AFH50 >= 2 AND WS-CND-VYC33
                MOVE WS-NUM-DPN41 TO WS-NUM-FRW88
            END-IF.
        PROGRAM-DONE.
            STOP RUN.
       END PROGRAM COBRAND-00007007-54.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007007-54-SUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ZSERIES.
       OBJECT-COMPUTER. ZSERIES.
       SPECIAL-NAMES.
           CLASS WS-CLS-NJL70 IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM-LMF46 PIC S99999 VALUE ZEROES.
               88 WS-CND-HQK32 VALUE 5 THRU 10.
       01 WS-NUM-PRJ15 PIC 999999V9 VALUE 64986.1.
       01 WS-NUM-XMJ9 BINARY-LONG VALUE -759780535.
               88 WS-CND-NHG63 VALUE 4 THRU 8.
       01 WS-NUM-YAJ92 PIC 999V9 VALUE 627.2.
       01 WS-NUM-FYC54 PIC 99999 VALUE 18965.
       01 WS-NUM-TGB26 PIC 9(4) VALUE 3363.
       01 WS-CTR-BMU1 PIC 9(5) VALUE 0.
       01 WS-TXT-JHV13 PIC X(20) VALUE "FLAG".
       01 WS-TXT-RCW10 PIC X(8) VALUE "QTY".
       01 WS-TXT-KVZ75 PIC X(12) VALUE ALL "-".
       01 WS-GRP-ESC26.
               05 WS-ROW-AVK66 OCCURS 10 TIMES.
                  10 WS-ARR-KGF30-ITEM PIC 9(4)V9.
                  10 FILLER PIC X(2).
       01 WS-SUB-MSK28 PIC 9(3) VALUE 0.
       01 WS-GRP-XZZ91.
               05 WS-NUM-JSL94 PIC 9(2)V999 VALUE 57.721.
               05 WS-RED-MZH32 REDEFINES WS-NUM-JSL94 PIC X(3).
       01 WS-REC-FKF97.
               05 WS-NUM-TYX54 PIC 9(6) VALUE 911820.
               05 WS-TXT-JCS8 PIC X(8) VALUE "INVOICE".
               05 FILLER PIC X(1) VALUE ALL "-".
       01 WS-REC-RHN41 VALUE ZEROES.
               05 WS-NUM-YTD33 PIC 9(6).
               05 WS-TXT-ZQE25 PIC X(8).
               05 FILLER PIC X(1).
       01 WS-OVL-WBZ35 REDEFINES WS-REC-RHN41.
               05 WS-OVX-CNR40 PIC X(15).
       LINKAGE SECTION.
       01 LK-NUM-WYC38 PIC S9(2).
       01 LK-TXT-ZEV47 PIC X(20).
       PROCEDURE DIVISION USING LK-NUM-WYC38 LK-TXT-ZEV47.
            COMPUTE LK-NUM-WYC38 = WS-NUM-TGB26.
            ADD 5 WS-NUM-XMJ9 TO WS-NUM-XMJ9.
            PERFORM UNTIL WS-CTR-BMU1 > 3
                MOVE "AMO" TO WS-RED-MZH32
                INSPECT WS-TXT-JCS8 TALLYING WS-NUM-YAJ92 FOR ALL "A"
                PERFORM VARYING WS-SUB-MSK28 FROM 1 BY 2 UNTIL
                        WS-SUB-MSK28 > 10
                    IF WS-TXT-ZQE25 IS NOT EQUAL TO "TRAILER" AND
                            LK-NUM-WYC38 > LK-NUM-WYC38
                        EVALUATE WS-NUM-LMF46
                            WHEN 34
                                DISPLAY 9964 WS-NUM-XMJ9
                            WHEN 1103
                                MOVE ZEROS TO WS-NUM-YTD33
                            WHEN OTHER
                                MOVE "PARTS" TO WS-TXT-RCW10
                        END-EVALUATE
                        MOVE WS-REC-FKF97 TO WS-REC-RHN41
                    END-IF
                END-PERFORM
                ADD 1 TO WS-CTR-BMU1
            END-PERFORM
            PERFORM P01-LOGIC THRU P01-EXIT.
        P01-LOGIC.
            STRING WS-TXT-JHV13 DELIMITED BY SIZE
                   "ACCOUNT" DELIMITED BY SIZE
                   INTO WS-TXT-JCS8
            END-STRING.
        P01-EXIT.
            EXIT.
        P02-LOGIC.
            SUBTRACT 846 FROM WS-NUM-JSL94.
        P03-LOGIC.
            PERFORM P04-LOGIC THROUGH P04-EXIT.
        P04-LOGIC.
            DISPLAY "SUM".
        P04-EXIT.
            EXIT.
        PROGRAM-DONE.
            EXIT PROGRAM.
       END PROGRAM COBRAND-00007007-54-SUB.
