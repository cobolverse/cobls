       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007001-16.
      *> crustsmith seed=7001
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WS-FIL-CYT97 ASSIGN TO "COBRAND-00007001-16.DAT".
           SELECT WS-SRT-SYZ6 ASSIGN TO "COBRAND-00007001-16S.SRT".
           SELECT WS-SIN-XVD11 ASSIGN TO "COBRAND-00007001-16IN.DAT".
           SELECT WS-SOU-EXV92 ASSIGN TO "COBRAND-00007001-16OUT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD WS-FIL-CYT97.
       01 WS-REC-FFD47 PIC X(24).
       SD WS-SRT-SYZ6.
       01 WS-SRCD-XAQ79 PIC X(20).
       FD WS-SIN-XVD11.
       01 WS-SRIN-RUY53 PIC X(20).
       FD WS-SOU-EXV92.
       01 WS-SROUT-YCM58 PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-NUM-YSS72 PIC 9999 VALUE 4161.
               88 WS-CND-YWJ42 VALUE 8 THRU 13.
       01 WS-NUM-XLV95 PIC 9(3) VALUE 369.
       01 WS-NUM-EWH5 PIC S9(5) VALUE -28759.
       01 WS-CTR-YSD37 PIC 9(5) VALUE 0.
       01 WS-CTR-PYP55 PIC 9(5) VALUE 0.
       01 WS-CTR-HGV41 PIC 9(5) VALUE 0.
       01 WS-TXT-ARD8 PIC X(6) VALUE "HEADER".
       01 WS-TXT-QXX61 PIC X(20) VALUE "PARTS".
       01 WS-GRP-HKD96.
               05 WS-ROW-YGF72 OCCURS 6 TIMES.
                  10 WS-ARR-JYK51-ITEM PIC S9(6).
                  10 FILLER PIC X(1).
       01 WS-SUB-NHS40 PIC 9(3) VALUE 0.
       01 WS-GRP-USW90.
               05 WS-ROW-YDA79 OCCURS 6 TIMES.
                  10 WS-ARR-NAN33-ITEM PIC 99V999.
                  10 FILLER PIC X(5).
       01 WS-SUB-WYT37 PIC 9(3) VALUE 0.
       01 WS-GRP-EDD49.
               05 WS-ARR-JAJ12-ITEM PIC S9(4)V999 OCCURS 9 TIMES.
       01 WS-SUB-GMN79 PIC 9(3) VALUE 0.
       01 WS-GRP-RQT40.
               05 WS-NUM-QJZ89 PIC 9(6) VALUE 909106.
               05 WS-RED-WKC15 REDEFINES WS-NUM-QJZ89 PIC X(4).
       01 WS-REC-UPS76.
               05 FILLER PIC X(1) VALUE SPACES.
               05 WS-NUM-YTY60 PIC 9(4) VALUE 1335.
               05 FILLER PIC X(2) VALUE SPACE.
               05 WS-NUM-RGM2 PIC 9(3) VALUE 145.
               05 WS-NUM-WNX48 PIC 9(2) VALUE 80.
               05 WS-TXT-LKW48 PIC X(4) VALUE QUOTE.
               05 FILLER PIC X(1) VALUE ALL "-".
       01 WS-REC-DRZ50 VALUE ZERO.
               05 FILLER PIC X(1).
               05 WS-NUM-JGW65 PIC 9(4).
               05 FILLER PIC X(2).
               05 WS-NUM-ALV42 PIC 9(3).
               05 WS-NUM-MXY45 PIC 9(2).
               05 WS-TXT-AUT30 PIC X(4).
               05 FILLER PIC X(1).
       01 WS-OVL-RHN44 REDEFINES WS-REC-DRZ50.
               05 WS-OVX-LQZ84 PIC X(17).
       01 WS-EOF-GLV64 PIC 9 VALUE 0.
       PROCEDURE DIVISION.
            STRING WS-RED-WKC15 DELIMITED BY SIZE
                   "NAME" DELIMITED BY SIZE
                   INTO WS-OVX-LQZ84
            END-STRING
        *> guard clause
            MULTIPLY WS-NUM-MXY45 BY WS-NUM-WNX48.
            COMPUTE WS-NUM-QJZ89 = WS-NUM-RGM2 * 665 - WS-NUM-JGW65.
            DISPLAY 783.
            MOVE WS-NUM-EWH5 TO WS-NUM-MXY45.
            OPEN OUTPUT WS-FIL-CYT97.
            MOVE "DETAIL" TO WS-REC-FFD47.
            WRITE WS-REC-FFD47.
            CLOSE WS-FIL-CYT97.
            OPEN INPUT WS-FIL-CYT97.
            MOVE 0 TO WS-EOF-GLV64.
            READ WS-FIL-CYT97
                AT END MOVE 1 TO WS-EOF-GLV64
            END-READ
            IF WS-EOF-GLV64 = 0
                DISPLAY "REC: " WS-REC-FFD47
            END-IF
            CLOSE WS-FIL-CYT97.
            PERFORM UNTIL WS-CTR-YSD37 > 8
                COMPUTE WS-NUM-JGW65 = 8059
                ADD 1 TO WS-CTR-YSD37
            END-PERFORM
            PERFORM P02-LOGIC THRU P02-EXIT.
            CALL "COBRAND-00007001-16-SUB" USING BY REFERENCE
                    WS-TXT-QXX61.
            IF WS-TXT-ARD8 IS NOT EQUAL TO "CUSTOM"
                DIVIDE WS-NUM-YSS72 BY 8233 GIVING WS-NUM-EWH5 REMAINDER
                        WS-NUM-EWH5
                EVALUATE WS-NUM-ALV42
                    WHEN 704
                        DISPLAY WS-NUM-YSS72
                    WHEN 5
                        MOVE WS-NUM-WNX48 TO WS-NUM-WNX48
                    WHEN OTHER
                        DISPLAY 82 WS-NUM-RGM2
                END-EVALUATE
            END-IF
            MOVE WS-RED-WKC15 TO WS-TXT-ARD8.
            INSPECT WS-TXT-ARD8 TALLYING WS-NUM-WNX48 FOR ALL "U".
            OPEN OUTPUT WS-SIN-XVD11.
            MOVE "HEADER" TO WS-SRIN-RUY53.
            WRITE WS-SRIN-RUY53.
            MOVE "LINE" TO WS-SRIN-RUY53.
            WRITE WS-SRIN-RUY53.
            MOVE "CUSTOMER" TO WS-SRIN-RUY53.
            WRITE WS-SRIN-RUY53.
            CLOSE WS-SIN-XVD11.
            SORT WS-SRT-SYZ6 ASCENDING KEY WS-SRCD-XAQ79 USING
                    WS-SIN-XVD11 GIVING WS-SOU-EXV92.
            PERFORM VARYING WS-SUB-NHS40 FROM 1 BY 2 UNTIL WS-SUB-NHS40
                    > 6
                MOVE WS-REC-DRZ50 TO WS-REC-UPS76
                IF WS-NUM-WNX48 > WS-NUM-EWH5
                    SET WS-CND-YWJ42 TO TRUE
                    OPEN OUTPUT WS-SIN-XVD11
                    MOVE "ACCOUNT" TO WS-SRIN-RUY53
                    WRITE WS-SRIN-RUY53
                    MOVE "BATCH" TO WS-SRIN-RUY53
                    WRITE WS-SRIN-RUY53
                    MOVE "BALANCE" TO WS-SRIN-RUY53
                    WRITE WS-SRIN-RUY53
                    CLOSE WS-SIN-XVD11
                    SORT WS-SRT-SYZ6 ASCENDING KEY WS-SRCD-XAQ79 USING
                            WS-SIN-XVD11 GIVING WS-SOU-EXV92
                    UNSTRING WS-TXT-QXX61 DELIMITED BY ALL "I"
                           INTO WS-TXT-QXX61 WS-TXT-LKW48 WS-RED-WKC15
                                   WS-TXT-AUT30
                    END-UNSTRING
                END-IF
            END-PERFORM.
        P01-LOGIC.
            SET WS-CND-YWJ42 TO TRUE.
            STRING WS-TXT-AUT30 DELIMITED BY SIZE
                   "CUSTOMER" DELIMITED BY SIZE
                   INTO WS-OVX-LQZ84
            END-STRING
        *> happy path
            UNSTRING WS-TXT-QXX61 DELIMITED BY ALL "P"
                   INTO WS-TXT-LKW48 WS-TXT-ARD8 WS-OVX-LQZ84
                           WS-RED-WKC15
            END-UNSTRING
        *> edge case
            DIVIDE WS-CTR-YSD37 BY 6 GIVING WS-NUM-YSS72 REMAINDER
                    WS-NUM-MXY45.
            PERFORM VARYING WS-SUB-WYT37 FROM 1 BY 1 UNTIL WS-SUB-WYT37
                    > 6
                PERFORM VARYING WS-SUB-GMN79 FROM 1 BY 1 UNTIL
                        WS-SUB-GMN79 > 9
                    SET WS-CND-YWJ42 TO TRUE
                END-PERFORM
                IF WS-NUM-EWH5 < WS-ARR-NAN33-ITEM(WS-SUB-WYT37)
                    MOVE WS-REC-UPS76 TO WS-REC-DRZ50
                    OPEN OUTPUT WS-FIL-CYT97
                    MOVE "AMOUNT" TO WS-REC-FFD47
                    WRITE WS-REC-FFD47
                    CLOSE WS-FIL-CYT97
                    OPEN INPUT WS-FIL-CYT97
                    MOVE 0 TO WS-EOF-GLV64
                    READ WS-FIL-CYT97
                        AT END MOVE 1 TO WS-EOF-GLV64
                    END-READ
                    IF WS-EOF-GLV64 = 0
                        DISPLAY "REC: " WS-REC-FFD47
                    END-IF
                    CLOSE WS-FIL-CYT97
                    CALL "COBRAND-00007001-16-SUB" USING WS-TXT-QXX61
                END-IF
                INSPECT WS-TXT-LKW48 TALLYING WS-NUM-ALV42 FOR ALL "7"
            END-PERFORM.
        P02-LOGIC.
            DIVIDE WS-NUM-QJZ89 BY 387 GIVING WS-NUM-ALV42 REMAINDER
                    WS-NUM-ALV42.
            IF WS-NUM-RGM2 IS EQUAL TO 425
                GO TO P02-EXIT
            END-IF.
        P02-EXIT.
            EXIT.
        P03-LOGIC.
            MOVE 333858 TO WS-NUM-QJZ89.
            IF WS-CND-YWJ42
                PERFORM UNTIL WS-CTR-PYP55 > 7
                    PERFORM UNTIL WS-CTR-HGV41 > 9
                        DISPLAY WS-NUM-QJZ89
                        ADD 1 TO WS-CTR-HGV41
                    END-PERFORM
                    ADD 1 TO WS-CTR-PYP55
                END-PERFORM
                ELSE
                IF WS-NUM-EWH5 <= 1
                    GO TO P03-EXIT
                END-IF
            END-IF.
        P03-EXIT.
            EXIT.
        PROGRAM-DONE.
            STOP RUN.
       END PROGRAM COBRAND-00007001-16.
       identification division.
       PROGRAM-ID. COBRAND-00007001-16-SUB IS RECURSIVE PROGRAM.
       data division.
       WORKING-STORAGE SECTION.
       01 WS-NUM-UVD1 PIC S9(7) VALUE 7858550.
               88 WS-CND-KKW76 VALUE 4 THRU 12.
       01 ws-num-guv94 pic 9(7) value zero.
       01 WS-NUM-LXB28 PIC S9(4) VALUE -7135.
       01 ws-num-sla52 pic 9(7)v99 value zeroes.
       01 ws-num-pra95 pic 999 value 761.
       01 ws-num-yuc51 pic 9(2)v9 value 74.0.
       01 WS-CTR-MKN29 PIC 9(5) VALUE 0.
       01 WS-TXT-VFC7 PIC X(8) VALUE "AMOUNT".
       01 WS-TXT-UDE41 PIC X(12) VALUE "PRICE".
       01 WS-TXT-KSC77 PIC X(10) VALUE "RECORD".
       01 ws-txt-cre54 pic x(5) value space.
       01 ws-grp-tlk89.
               05 ws-arr-fpp20-item pic s99 occurs 9 times.
       01 WS-SUB-EYW15 PIC 9(3) VALUE 0.
       linkage section.
       01 LK-TXT-WJW30 PIC X(20).
       procedure division using lk-txt-wjw30.
            IF WS-TXT-CRE54 IS NOT EQUAL TO "ACCOU" AND WS-NUM-YUC51 >
                    814
                DISPLAY 6117
                DIVIDE WS-NUM-UVD1 BY 83 GIVING WS-NUM-LXB28
            end-if
            inspect ws-txt-ude41 tallying ws-num-uvd1 for all "4".
            move ws-txt-ude41 to ws-txt-ksc77.
            PERFORM P03-LOGIC.
        P01-LOGIC.
            PERFORM UNTIL WS-CTR-MKN29 > 2
                perform varying ws-sub-eyw15 from 1 by 1 until
                        ws-sub-eyw15 > 9
                    COMPUTE WS-NUM-UVD1 =
                            (WS-ARR-FPP20-ITEM(WS-SUB-EYW15) / 91)
                    if ws-num-yuc51 is less than ws-ctr-mkn29 or
                            ws-num-pra95 is less than 384
                        compute ws-num-yuc51 = 9554 +
                                WS-ARR-FPP20-ITEM(WS-SUB-EYW15) +
                                WS-NUM-SLA52 * WS-NUM-LXB28
                        else
                        MOVE ZEROES TO WS-NUM-UVD1
                    END-IF
                END-PERFORM
                add 1 to ws-ctr-mkn29
            end-perform.
        p02-logic.
            move "AMOUNT" to lk-txt-wjw30.
        P02-EXIT.
            exit.
        P03-LOGIC.
            EVALUATE WS-NUM-YUC51
                WHEN 3
                    MULTIPLY WS-NUM-LXB28 BY WS-NUM-YUC51
                WHEN 225
                    display "BATCH"
                when 22
                    move -4852696 to ws-num-uvd1
                WHEN OTHER
                    ADD WS-NUM-SLA52 TO WS-NUM-SLA52
            end-evaluate.
        P04-LOGIC.
            set ws-cnd-kkw76 to true.
        P04-EXIT.
            exit.
        program-done.
            exit program.
       END PROGRAM COBRAND-00007001-16-SUB.
