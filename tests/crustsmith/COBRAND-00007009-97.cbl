       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007009-97.
      *> crustsmith seed=7009
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ZSERIES.
       OBJECT-COMPUTER. GNU-LINUX.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WS-FIL-GDL11 ASSIGN TO "COBRAND-00007009-97.DAT".
           SELECT WS-SRT-ATW9 ASSIGN TO "COBRAND-00007009-97S.SRT".
           SELECT WS-SIN-XQE39 ASSIGN TO "COBRAND-00007009-97IN.DAT".
           SELECT WS-SOU-QKS92 ASSIGN TO "COBRAND-00007009-97OUT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD WS-FIL-GDL11.
       01 WS-REC-EYE9 PIC X(16).
       SD WS-SRT-ATW9.
       01 WS-SRCD-JCY59 PIC X(20).
       FD WS-SIN-XQE39.
       01 WS-SRIN-LWY28 PIC X(20).
       FD WS-SOU-QKS92.
       01 WS-SROUT-NAS72 PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-NUM-BDX87 PIC 9(7) BINARY VALUE 3781953.
               88 WS-CND-DAB91 VALUE 6 THRU 8.
       01 WS-NUM-NFC24 PIC 9(2) VALUE 92.
       01 WS-NUM-WPG43 BINARY-LONG VALUE ZEROES.
       01 WS-CTR-SBZ36 PIC 9(5) VALUE 0.
       01 WS-CTR-AKC55 PIC 9(5) VALUE 0.
       01 WS-CTR-YZY18 PIC 9(5) VALUE 0.
       01 WS-CTR-DFX36 PIC 9(5) VALUE 0.
       01 WS-CTR-MQY37 PIC 9(5) VALUE 0.
       01 WS-CTR-TJY42 PIC 9(5) VALUE 0.
       01 WS-TXT-CAA80 PIC X(6) VALUE "SUM".
       01 WS-TXT-FCS85 PIC X(15) VALUE SPACES.
       01 WS-GRP-LQP99.
               05 WS-ROW-ANG24 OCCURS 3 TIMES.
                  10 WS-ARR-NGD20-ITEM PIC 9(4).
                  10 FILLER PIC X(3).
       01 WS-SUB-GMK49 PIC 9(3) VALUE 0.
       01 WS-GRP-KSF43.
               05 WS-ARR-GBL40-ITEM PIC 9999 OCCURS 3 TIMES.
       01 WS-SUB-NAN45 PIC 9(3) VALUE 0.
       01 WS-EOF-KJG15 PIC 9 VALUE 0.
       PROCEDURE DIVISION.
        MAIN-SECT SECTION.
            MOVE -703150165 TO WS-NUM-WPG43.
            COMPUTE WS-NUM-NFC24 = (WS-NUM-WPG43 / 433) + WS-NUM-NFC24 -
                    WS-NUM-BDX87.
            PERFORM UNTIL WS-CTR-SBZ36 > 9
                SET WS-CND-DAB91 TO TRUE
                ADD 1 TO WS-CTR-SBZ36
            END-PERFORM
            OPEN OUTPUT WS-FIL-GDL11.
            MOVE "COUNT" TO WS-REC-EYE9.
            WRITE WS-REC-EYE9.
            CLOSE WS-FIL-GDL11.
            OPEN INPUT WS-FIL-GDL11.
            MOVE 0 TO WS-EOF-KJG15.
            READ WS-FIL-GDL11
                AT END MOVE 1 TO WS-EOF-KJG15
            END-READ
            IF WS-EOF-KJG15 = 0
                DISPLAY "REC: " WS-REC-EYE9
            END-IF
            CLOSE WS-FIL-GDL11.
            ADD 305 WS-NUM-WPG43 TO WS-NUM-BDX87.
        *> odd corner
            IF WS-NUM-BDX87 IS GREATER THAN WS-NUM-BDX87 OR WS-CTR-SBZ36
                    >= 256
                DISPLAY WS-NUM-WPG43
                ELSE
                EVALUATE WS-CTR-SBZ36
                    WHEN 1
                        MOVE "AMOUNT" TO WS-TXT-FCS85
                    WHEN 1805
                        DISPLAY 2504
                    WHEN 5456
                        MOVE "TRAILER" TO WS-TXT-FCS85
                    WHEN OTHER
                        MOVE WS-NUM-NFC24 TO WS-NUM-BDX87
                END-EVALUATE
            END-IF
            UNSTRING WS-TXT-FCS85 DELIMITED BY ALL "I"
                   INTO WS-TXT-FCS85 WS-TXT-CAA80
            END-UNSTRING
            PERFORM VARYING WS-SUB-GMK49 FROM 1 BY 2 UNTIL WS-SUB-GMK49
                    > 3
                IF WS-NUM-WPG43 = WS-NUM-BDX87
                    MOVE 5220562 TO WS-NUM-BDX87
                    ELSE
                    IF WS-CTR-SBZ36 < WS-ARR-NGD20-ITEM(WS-SUB-GMK49)
                        STRING WS-TXT-FCS85 DELIMITED BY SIZE
                               "RUN" DELIMITED BY SIZE
                               INTO WS-TXT-CAA80
                        END-STRING
                        IF WS-NUM-NFC24 > 45
                            OPEN OUTPUT WS-FIL-GDL11
                            MOVE "BATCH" TO WS-REC-EYE9
                            WRITE WS-REC-EYE9
                            CLOSE WS-FIL-GDL11
                            OPEN INPUT WS-FIL-GDL11
                            MOVE 0 TO WS-EOF-KJG15
                            READ WS-FIL-GDL11
                                AT END MOVE 1 TO WS-EOF-KJG15
                            END-READ
                            IF WS-EOF-KJG15 = 0
                                DISPLAY "REC: " WS-REC-EYE9
                            END-IF
                            CLOSE WS-FIL-GDL11
                            OPEN OUTPUT WS-SIN-XQE39
                            MOVE "TOTAL" TO WS-SRIN-LWY28
                            WRITE WS-SRIN-LWY28
                            MOVE "PARTS" TO WS-SRIN-LWY28
                            WRITE WS-SRIN-LWY28
                            CLOSE WS-SIN-XQE39
                            SORT WS-SRT-ATW9 ASCENDING KEY WS-SRCD-JCY59
                                    USING WS-SIN-XQE39 GIVING
                                    WS-SOU-QKS92
                        END-IF
                    END-IF
                    MOVE "CODE" TO WS-TXT-CAA80
                END-IF
                PERFORM P02-LOGIC THRU P02-EXIT
                CALL "COBRAND-00007009-97-SUB" USING WS-TXT-FCS85
                        WS-NUM-WPG43
            END-PERFORM.
        S01-SECT SECTION.
        P01-LOGIC.
            MOVE 820142766 TO WS-NUM-WPG43.
            MULTIPLY 327 BY WS-CTR-SBZ36 GIVING WS-NUM-BDX87.
            PERFORM UNTIL WS-CTR-AKC55 > 3
                COMPUTE WS-NUM-BDX87 = 825 * 95 / 26
                EVALUATE WS-NUM-BDX87
                    WHEN 92
                        DISPLAY WS-TXT-FCS85 6
                    WHEN 2
                        MOVE -845434323 TO WS-NUM-WPG43
                    WHEN 188
                        MOVE WS-NUM-WPG43 TO WS-NUM-NFC24
                    WHEN OTHER
                        DISPLAY WS-NUM-BDX87
                END-EVALUATE
                ADD 1 TO WS-CTR-AKC55
            END-PERFORM
            IF WS-CTR-SBZ36 IS GREATER THAN 889
                INSPECT WS-TXT-CAA80 TALLYING WS-NUM-NFC24 FOR ALL "6"
                PERFORM UNTIL WS-CTR-YZY18 > 3
                    DISPLAY 8 157
                    ADD 1 TO WS-CTR-YZY18
                END-PERFORM
                INSPECT WS-TXT-CAA80 TALLYING WS-NUM-NFC24 FOR ALL "7"
            END-IF.
        P01-EXIT.
            EXIT.
        S02-SECT SECTION.
        P02-LOGIC.
            SET WS-CND-DAB91 TO TRUE.
            UNSTRING WS-TXT-FCS85 DELIMITED BY ALL "H"
                   INTO WS-TXT-CAA80 WS-TXT-FCS85
            END-UNSTRING.
        P02-EXIT.
            EXIT.
        S03-SECT SECTION.
        P03-LOGIC.
            COMPUTE WS-NUM-WPG43 = 67.
            IF WS-CTR-YZY18 > 4916
                DISPLAY WS-TXT-FCS85 773
                PERFORM UNTIL WS-CTR-DFX36 > 12
                    OPEN OUTPUT WS-FIL-GDL11
                    MOVE "RECORD" TO WS-REC-EYE9
                    WRITE WS-REC-EYE9
                    CLOSE WS-FIL-GDL11
                    OPEN INPUT WS-FIL-GDL11
                    MOVE 0 TO WS-EOF-KJG15
                    READ WS-FIL-GDL11
                        AT END MOVE 1 TO WS-EOF-KJG15
                    END-READ
                    IF WS-EOF-KJG15 = 0
                        DISPLAY "REC: " WS-REC-EYE9
                    END-IF
                    CLOSE WS-FIL-GDL11
                    ADD 1 TO WS-CTR-DFX36
                END-PERFORM
            END-IF
            PERFORM UNTIL WS-CTR-MQY37 > 2
                IF WS-NUM-WPG43 <= WS-NUM-BDX87
                    GO TO P03-EXIT
                END-IF
                ADD 1 TO WS-CTR-MQY37
            END-PERFORM
            MULTIPLY WS-NUM-WPG43 BY WS-NUM-NFC24.
        *> sanity check
        P03-EXIT.
            EXIT.
        P04-LOGIC.
            PERFORM UNTIL WS-CTR-TJY42 > 2
                STRING WS-TXT-FCS85 DELIMITED BY SIZE
                       "COUNT" DELIMITED BY SIZE
                       INTO WS-TXT-CAA80
                END-STRING
                ADD 1 TO WS-CTR-TJY42
            END-PERFORM
            COMPUTE WS-NUM-NFC24 = (WS-CTR-YZY18 + WS-NUM-NFC24 + 87).
        P04-EXIT.
            EXIT.
        PROGRAM-DONE SECTION.
            STOP RUN.
       END PROGRAM COBRAND-00007009-97.
       identification division.
       PROGRAM-ID. COBRAND-00007009-97-SUB.
       ENVIRONMENT DIVISION.
       configuration section.
       object-computer. gnu-linux.
       special-names.
           class ws-cls-jbq2 is "A" thru "Z" " ".
       DATA DIVISION.
       working-storage section.
       01 ws-num-kra68 pic s9(6)v99 value 13480.72.
       01 WS-NUM-FNK27 PIC S9999V9 VALUE 206.3.
       01 ws-num-agw43 pic 999999v99 packed-decimal value 906866.89.
       01 ws-num-rld97 binary-double value -8345824546942855.
               88 WS-CND-FGH28 VALUE 43.
       01 WS-NUM-HZC86 PIC S9(5) VALUE 89310.
               88 WS-CND-JTD37 VALUE 8 THRU 12.
       01 WS-NUM-SRW73 PIC 999V9 VALUE 306.6.
       01 WS-CTR-JAY19 PIC 9(5) VALUE 0.
       01 WS-TXT-LYF28 PIC X(6) VALUE ZEROS.
       01 WS-TXT-WVJ67 PIC X(10) VALUE "TRAILER".
       01 WS-GRP-UYT25.
               05 ws-arr-ymd20-item pic 999999 occurs 6 times.
       01 WS-SUB-QTW26 PIC 9(3) VALUE 0.
       01 ws-grp-xrg79.
               05 WS-ARR-ASG35-ITEM PIC S9(7) OCCURS 10 TIMES.
       01 WS-SUB-JYP82 PIC 9(3) VALUE 0.
       01 ws-grp-zvm25.
               05 WS-NUM-YVV18 PIC 9(7) VALUE 5756966.
               05 WS-RED-DZB60 REDEFINES WS-NUM-YVV18 PIC X(7).
       01 WS-REC-QRR73.
               05 filler pic x(3) value space.
               05 ws-num-jpz91 pic 9(6) value 923828.
               05 WS-TXT-WJQ93 PIC X(4) VALUE "QTY".
               05 FILLER PIC X(2) VALUE ALL "-".
               05 WS-TXT-HKS25 PIC X(10) VALUE "PARTS".
               05 WS-NUM-FVH58 PIC 9(4) VALUE 5218.
       01 WS-REC-JQT15 VALUE ZEROES.
               05 filler pic x(3).
               05 ws-num-emj12 pic 9(6).
               05 ws-txt-bsr86 pic x(4).
               05 FILLER PIC X(2).
               05 WS-TXT-SSM41 PIC X(10).
               05 WS-NUM-RYW26 PIC 9(4).
       01 WS-OVL-AFK52 REDEFINES WS-REC-JQT15.
               05 WS-OVX-DBH5 PIC X(27).
               05 ws-ovx-jyf85 pic x(2).
       linkage section.
       01 LK-TXT-JRU56 PIC X(15).
       01 lk-num-pxd80 binary-long.
       PROCEDURE DIVISION USING LK-TXT-JRU56 LK-NUM-PXD80.
        main-sect section.
            COMPUTE WS-NUM-HZC86 = WS-NUM-AGW43 * WS-NUM-SRW73 + 59 *
                    2132.
            display ws-num-yvv18 ws-txt-hks25.
            set ws-cnd-fgh28 to true.
            if ws-num-kra68 < 489 and ws-ovx-jyf85 is not equal to "RA"
                multiply lk-num-pxd80 by ws-num-fnk27
                else
                if ws-num-fvh58 <= 3774
                    MOVE WS-TXT-WJQ93 TO LK-TXT-JRU56
                    ELSE
                    MOVE WS-REC-QRR73 TO WS-REC-JQT15
                    EVALUATE WS-NUM-KRA68
                        WHEN 6146
                            DISPLAY "REPORT"
                        WHEN 5
                            DISPLAY 331
                        WHEN OTHER
                            display "RECORD"
                    END-EVALUATE
                end-if
            end-if
            perform p04-logic.
        s01-sect section.
        P01-LOGIC.
            inspect ws-txt-hks25 tallying lk-num-pxd80 for all "X".
            ADD WS-NUM-AGW43 TO WS-NUM-HZC86.
            perform until ws-ctr-jay19 > 4
                perform p04-logic
                ADD 1 TO WS-CTR-JAY19
            END-PERFORM.
        P02-LOGIC.
            perform varying ws-sub-jyp82 from 1 by 1 until ws-sub-jyp82
                    > 10
                DIVIDE WS-NUM-YVV18 BY 5 GIVING LK-NUM-PXD80
            END-PERFORM.
        s02-sect section.
        P03-LOGIC.
            STRING WS-OVX-JYF85 DELIMITED BY SIZE
                   "NAME" DELIMITED BY SIZE
                   into ws-ovx-jyf85
            end-string.
        p03-exit.
            EXIT.
        P04-LOGIC.
            COMPUTE WS-NUM-RLD97 = WS-CTR-JAY19.
        PROGRAM-DONE SECTION.
            EXIT PROGRAM.
       END PROGRAM COBRAND-00007009-97-SUB.
