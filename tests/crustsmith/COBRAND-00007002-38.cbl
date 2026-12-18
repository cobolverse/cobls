       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007002-38.
      *> crustsmith seed=7002
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WS-FIL-ZSJ8 ASSIGN TO "COBRAND-00007002-38.DAT".
           SELECT WS-SRT-ZVL46 ASSIGN TO "COBRAND-00007002-38S.SRT".
           SELECT WS-SIN-AJA79 ASSIGN TO "COBRAND-00007002-38IN.DAT".
           SELECT WS-SOU-PZE76 ASSIGN TO "COBRAND-00007002-38OUT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD WS-FIL-ZSJ8.
       01 WS-REC-BHT19 PIC X(21).
       SD WS-SRT-ZVL46.
       01 WS-SRCD-VYN91 PIC X(20).
       FD WS-SIN-AJA79.
       01 WS-SRIN-NHA56 PIC X(20).
       FD WS-SOU-PZE76.
       01 WS-SROUT-KVV10 PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-NUM-ZSK24 PIC 9(3)V999 VALUE 442.381.
       01 WS-NUM-XYT77 PIC S999 VALUE ZERO.
       01 WS-NUM-JJD14 PIC S9(2) VALUE ZEROES.
       01 WS-NUM-VWK98 PIC S9(7) VALUE 8093755.
       01 WS-NUM-JPV38 BINARY-LONG VALUE -139748834.
       01 WS-CTR-NCB51 PIC 9(5) VALUE 0.
       01 WS-CTR-QKB53 PIC 9(5) VALUE 0.
       01 WS-CTR-RAV43 PIC 9(5) VALUE 0.
       01 WS-CTR-GXA85 PIC 9(5) VALUE 0.
       01 WS-CTR-PRD21 PIC 9(5) VALUE 0.
       01 WS-TXT-YSX40 PIC X(6) VALUE "AMOUNT".
       01 WS-TXT-BHY16 PIC X(15) VALUE ALL "AB".
       01 WS-GRP-ZZY41.
               05 WS-ARR-GUW89-ITEM PIC 9(3) OCCURS 7 TIMES.
       01 WS-SUB-ELS43 PIC 9(3) VALUE 0.
       01 WS-GRP-CCP20.
               05 WS-ARR-RBD97-ITEM PIC S999999 OCCURS 3 TIMES.
       01 WS-SUB-XYP1 PIC 9(3) VALUE 0.
       01 WS-EOF-RVD52 PIC 9 VALUE 0.
       PROCEDURE DIVISION.
            COMPUTE WS-NUM-JJD14 = WS-NUM-XYT77.
            SUBTRACT WS-NUM-VWK98 FROM WS-NUM-XYT77.
            INSPECT WS-TXT-BHY16 TALLYING WS-NUM-VWK98 FOR ALL "6".
            STRING WS-TXT-BHY16 DELIMITED BY SIZE
                   "QTY" DELIMITED BY SIZE
                   INTO WS-TXT-BHY16
            END-STRING
            PERFORM VARYING WS-SUB-XYP1 FROM 1 BY 2 UNTIL WS-SUB-XYP1 >
                    3
                PERFORM UNTIL WS-CTR-NCB51 > 10
                    IF WS-NUM-ZSK24 = 751
                        MOVE "BATCH" TO WS-TXT-YSX40
                        DISPLAY WS-NUM-JJD14
                        INSPECT WS-TXT-BHY16 TALLYING WS-NUM-JJD14 FOR
                                ALL "8"
                    END-IF
                    EVALUATE WS-CTR-NCB51
                        WHEN 2
                            DISPLAY WS-NUM-JPV38
                        WHEN 54
                            DISPLAY WS-NUM-XYT77 7404
                        WHEN OTHER
                            DISPLAY WS-TXT-YSX40 WS-NUM-ZSK24
                    END-EVALUATE
                    OPEN OUTPUT WS-FIL-ZSJ8
                    MOVE "RUN" TO WS-REC-BHT19
                    WRITE WS-REC-BHT19
                    CLOSE WS-FIL-ZSJ8
                    OPEN INPUT WS-FIL-ZSJ8
                    MOVE 0 TO WS-EOF-RVD52
                    READ WS-FIL-ZSJ8
                        AT END MOVE 1 TO WS-EOF-RVD52
                    END-READ
                    IF WS-EOF-RVD52 = 0
                        DISPLAY "REC: " WS-REC-BHT19
                    END-IF
                    CLOSE WS-FIL-ZSJ8
                    ADD 1 TO WS-CTR-NCB51
                END-PERFORM
            END-PERFORM
            CALL "COBRAND-00007002-38-SUB" USING BY REFERENCE
                    WS-NUM-VWK98 WS-NUM-XYT77.
            UNSTRING WS-TXT-YSX40 DELIMITED BY SPACE
                   INTO WS-TXT-BHY16 WS-TXT-YSX40
            END-UNSTRING
            OPEN OUTPUT WS-FIL-ZSJ8.
            MOVE "FIELD" TO WS-REC-BHT19.
            WRITE WS-REC-BHT19.
            CLOSE WS-FIL-ZSJ8.
            OPEN INPUT WS-FIL-ZSJ8.
            MOVE 0 TO WS-EOF-RVD52.
            READ WS-FIL-ZSJ8
                AT END MOVE 1 TO WS-EOF-RVD52
            END-READ
            IF WS-EOF-RVD52 = 0
                DISPLAY "REC: " WS-REC-BHT19
            END-IF
            CLOSE WS-FIL-ZSJ8.
            DISPLAY 3.
            IF WS-NUM-JJD14 > WS-NUM-VWK98
                MOVE -620249884 TO WS-NUM-JPV38
                ELSE
                DISPLAY WS-TXT-YSX40 WS-NUM-ZSK24
                PERFORM P02-LOGIC
            END-IF.
        *> smoke test
        P01-LOGIC.
            PERFORM P02-LOGIC.
        *> edge case
            OPEN OUTPUT WS-SIN-AJA79.
            MOVE "RATE" TO WS-SRIN-NHA56.
            WRITE WS-SRIN-NHA56.
            MOVE "CODE" TO WS-SRIN-NHA56.
            WRITE WS-SRIN-NHA56.
            MOVE "REPORT" TO WS-SRIN-NHA56.
            WRITE WS-SRIN-NHA56.
            MOVE "ITEM" TO WS-SRIN-NHA56.
            WRITE WS-SRIN-NHA56.
            CLOSE WS-SIN-AJA79.
            SORT WS-SRT-ZVL46 ASCENDING KEY WS-SRCD-VYN91 USING
                    WS-SIN-AJA79 GIVING WS-SOU-PZE76.
            COMPUTE WS-NUM-VWK98 = WS-NUM-VWK98 * 5 - WS-NUM-ZSK24.
            PERFORM UNTIL WS-CTR-QKB53 > 4
                IF WS-NUM-JJD14 IS GREATER THAN 618 AND WS-NUM-ZSK24 <
                        WS-NUM-JPV38
                    GO TO P01-EXIT
                END-IF
                PERFORM UNTIL WS-CTR-RAV43 > 10
                    SUBTRACT 257 FROM WS-NUM-VWK98
                    ADD 1 TO WS-CTR-RAV43
                END-PERFORM
                ADD 1 TO WS-CTR-QKB53
            END-PERFORM.
        P01-EXIT.
            EXIT.
        P02-LOGIC.
            EVALUATE WS-NUM-ZSK24
                WHEN 8030
                    MOVE "BALANC" TO WS-TXT-YSX40
                WHEN 7
                    DIVIDE 130 BY 79 GIVING WS-NUM-JPV38
                WHEN OTHER
                    MOVE -55 TO WS-NUM-XYT77
            END-EVALUATE
            COMPUTE WS-NUM-VWK98 = (WS-CTR-QKB53 + WS-NUM-VWK98) - (4138
                    + 0).
            MOVE 696620739 TO WS-NUM-JPV38.
            STRING WS-TXT-BHY16 DELIMITED BY SIZE
                   "ORDER" DELIMITED BY SIZE
                   INTO WS-TXT-YSX40
            END-STRING
            SUBTRACT WS-CTR-QKB53 FROM WS-NUM-JPV38.
            PERFORM UNTIL WS-CTR-GXA85 > 9
                IF WS-TXT-BHY16 = "NAME"
                    SUBTRACT WS-CTR-QKB53 FROM WS-NUM-ZSK24
                END-IF
                EVALUATE WS-NUM-XYT77
                    WHEN 8
                        MOVE ZEROES TO WS-NUM-ZSK24
                    WHEN 3
                        DISPLAY "PRICE" 7
                    WHEN OTHER
                        MOVE 462.627 TO WS-NUM-ZSK24
                END-EVALUATE
                ADD 431 TO WS-NUM-VWK98 GIVING WS-NUM-JJD14
                ADD 1 TO WS-CTR-GXA85
            END-PERFORM
            IF WS-CTR-QKB53 < WS-CTR-RAV43
                COMPUTE WS-NUM-ZSK24 = (WS-CTR-QKB53 + WS-CTR-RAV43 -
                        WS-NUM-JJD14)
                ELSE
                COMPUTE WS-NUM-JJD14 = WS-NUM-ZSK24 * WS-NUM-JPV38 + 1 -
                        WS-CTR-GXA85
            END-IF
            PERFORM UNTIL WS-CTR-PRD21 > 6
                DISPLAY "INVOICE"
                ADD 1 TO WS-CTR-PRD21
            END-PERFORM
            UNSTRING WS-TXT-BHY16 DELIMITED BY SPACE
                   INTO WS-TXT-BHY16 WS-TXT-YSX40
            END-UNSTRING.
        PROGRAM-DONE.
            STOP RUN.
       END PROGRAM COBRAND-00007002-38.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007002-38-SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM-QLX41 PIC 9999 PACKED-DECIMAL VALUE 3680.
               88 WS-CND-NXA78 VALUE 3 THRU 10.
       01 WS-NUM-BKK24 PIC S9(8) COMP-5 VALUE 70878811.
       01 WS-NUM-UVC62 PIC 99 VALUE 40.
       01 WS-NUM-XHX42 PIC S9(9) COMP-5 VALUE 32970551.
       01 WS-NUM-WPT16 BINARY-SHORT VALUE -4399.
       01 WS-NUM-TQJ97 PIC S999999V999 VALUE 403397.991.
       01 WS-NUM-MZU60 BINARY-DOUBLE VALUE -641249468473711771.
       01 WS-CTR-WLA48 PIC 9(5) VALUE 0.
       01 WS-TXT-BKE89 PIC X(10) VALUE "QTY".
       01 WS-TXT-TWT43 PIC X(12) VALUE "BATCH".
       01 WS-TXT-NTQ35 PIC X(12) VALUE ALL "X".
       01 WS-TXT-BKP1 PIC X(6) VALUE SPACE.
       01 WS-GRP-VFW58.
               05 WS-ROW-PEU39 OCCURS 9 TIMES.
                  10 WS-ARR-JXP4-ITEM PIC 99.
                  10 FILLER PIC X(4).
       01 WS-SUB-AXT7 PIC 9(3) VALUE 0.
       01 WS-GRP-KSU24.
               05 WS-NUM-XDH60 PIC 99999 VALUE 26238.
               05 WS-RED-QCX55 REDEFINES WS-NUM-XDH60 PIC X(5).
       01 WS-REC-TXC23.
               05 WS-NUM-SNU91 PIC 9(6) VALUE 964027.
               05 WS-NUM-YWH47 PIC 9(4) VALUE 9996.
               05 WS-TXT-HVJ42 PIC X(10) VALUE ALL "-".
       01 WS-REC-PME27 VALUE ZEROS.
               05 WS-NUM-UJN13 PIC 9(6).
               05 WS-NUM-YGE46 PIC 9(4).
               05 WS-TXT-JZM37 PIC X(10).
       01 WS-OVL-QMD50 REDEFINES WS-REC-PME27.
               05 WS-OVX-AEQ8 PIC X(11).
               05 WS-OVX-VEA77 PIC X(9).
       LINKAGE SECTION.
       01 LK-NUM-LUU29 PIC S9(7).
       01 LK-NUM-KHG48 PIC S999.
       PROCEDURE DIVISION USING LK-NUM-LUU29 LK-NUM-KHG48.
        MAIN-SECT SECTION.
            EVALUATE WS-NUM-XHX42
                WHEN 630
                    DIVIDE WS-NUM-YGE46 BY 5317 GIVING WS-NUM-YGE46
                WHEN 870
                    DISPLAY WS-TXT-BKP1 WS-NUM-YWH47
                WHEN OTHER
                    MOVE WS-RED-QCX55 TO WS-OVX-AEQ8
            END-EVALUATE
            MOVE WS-NUM-UJN13 TO WS-NUM-YGE46.
            INSPECT WS-TXT-JZM37 TALLYING WS-NUM-XHX42 FOR ALL "4".
            SUBTRACT WS-NUM-UVC62 FROM WS-NUM-UJN13 GIVING WS-NUM-UVC62.
            DISPLAY 288 6.
            PERFORM UNTIL WS-CTR-WLA48 > 6
                SET WS-CND-NXA78 TO TRUE
                MOVE WS-REC-PME27 TO WS-REC-TXC23
                ADD 1 TO WS-CTR-WLA48
            END-PERFORM
            PERFORM P01-LOGIC THROUGH P01-EXIT.
        S01-SECT SECTION.
        P01-LOGIC.
            COMPUTE WS-NUM-BKK24 = WS-NUM-XHX42.
            PERFORM VARYING WS-SUB-AXT7 FROM 1 BY 1 UNTIL WS-SUB-AXT7 >
                    9
                UNSTRING WS-OVX-AEQ8 DELIMITED BY ALL "C"
                       INTO WS-TXT-TWT43 WS-RED-QCX55 WS-TXT-BKP1
                END-UNSTRING
            END-PERFORM
            STRING WS-OVX-VEA77 DELIMITED BY SIZE
                   "CUSTOMER" DELIMITED BY SIZE
                   INTO WS-TXT-JZM37
            END-STRING
            IF WS-NUM-XDH60 >= 1493 OR WS-CND-NXA78
                PERFORM S02-SECT
            END-IF.
        P01-EXIT.
            EXIT.
        P02-LOGIC.
            IF WS-NUM-WPT16 > WS-NUM-BKK24
                MOVE "ITEM" TO WS-TXT-JZM37
            END-IF.
        S02-SECT SECTION.
        P03-LOGIC.
            COMPUTE LK-NUM-LUU29 = 7.
        PROGRAM-DONE SECTION.
            GOBACK.
       END PROGRAM COBRAND-00007002-38-SUB.
