       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007006-85.
      *> crustsmith seed=7006
       environment division.
       configuration section.
       SOURCE-COMPUTER. X86-64.
       object-computer. gnu-linux.
       special-names.
           class ws-cls-fxf72 is "0" thru "9" "A" thru "F".
       INPUT-OUTPUT SECTION.
       file-control.
           select ws-fil-sug1 assign to "COBRAND-00007006-85.DAT".
           select ws-srt-bpn28 assign to "COBRAND-00007006-85S.SRT".
           SELECT WS-SIN-TWK24 ASSIGN TO "COBRAND-00007006-85IN.DAT".
           select ws-sou-akr34 assign to "COBRAND-00007006-85OUT.DAT".
       data division.
       FILE SECTION.
       fd ws-fil-sug1.
       01 WS-REC-VMK51 PIC X(29).
       SD WS-SRT-BPN28.
       01 WS-SRCD-FXT71 PIC X(20).
       fd ws-sin-twk24.
       01 WS-SRIN-PMC29 PIC X(20).
       fd ws-sou-akr34.
       01 WS-SROUT-TAU43 PIC X(20).
       working-storage section.
       01 ws-num-kun77 pic s9999 value -466.
       01 ws-num-dtp53 pic 9999 value 9049.
       01 WS-NUM-RAW7 PIC 9(2) PACKED-DECIMAL VALUE 41.
       01 ws-num-epj54 pic 9(2) value 36.
       01 ws-ctr-mxn57 pic 9(5) value 0.
       01 WS-CTR-XLW92 PIC 9(5) VALUE 0.
       01 ws-ctr-juk9 pic 9(5) value 0.
       01 ws-txt-ebb32 pic x(6) value "RATE".
       01 WS-TXT-NRQ35 PIC X(5) VALUE "ITEM".
       01 WS-GRP-EVJ49.
               05 ws-arr-xyw64-item pic 9(3) occurs 3 times.
       01 ws-sub-atg7 pic 9(3) value 0.
       01 ws-grp-qfx3.
               05 ws-row-rkg75 occurs 7 times.
                  10 WS-ARR-PUA94-ITEM PIC 99.
                  10 filler pic x(4).
       01 ws-sub-sjy57 pic 9(3) value 0.
       01 WS-GRP-LNM91.
               05 ws-row-quu98 occurs 8 times.
                  10 WS-ARR-QWQ67-ITEM PIC S9(6).
                  10 FILLER PIC X(2).
       01 WS-SUB-JTL21 PIC 9(3) VALUE 0.
       01 WS-GRP-FNQ75.
               05 ws-row-rka29 occurs 6 times.
                  10 ws-arr-wdz7-item pic s99.
                  10 FILLER PIC X(2).
       01 WS-SUB-JBU64 PIC 9(3) VALUE 0.
       01 WS-REC-CRC80.
               05 FILLER PIC X(1) VALUE SPACE.
               05 ws-num-qvz83 pic 9(4) value 2160.
               05 WS-NUM-SLE61 PIC 9(2) VALUE 11.
               05 ws-txt-plp46 pic x(8) value "FIELD".
               05 ws-txt-arl67 pic x(4) value "CUST".
               05 filler pic x(1) value space.
       01 WS-REC-VZX68 VALUE ZERO.
               05 filler pic x(1).
               05 ws-num-cnw69 pic 9(4).
               05 WS-NUM-ZDG14 PIC 9(2).
               05 ws-txt-lmq22 pic x(8).
               05 ws-txt-huq28 pic x(4).
               05 FILLER PIC X(1).
       01 WS-OVL-TQF16 REDEFINES WS-REC-VZX68.
               05 ws-ovx-xdu48 pic x(16).
               05 ws-ovx-sxl89 pic x(4).
       01 WS-EOF-DTA10 PIC 9 VALUE 0.
       PROCEDURE DIVISION.
            move "LINE" to ws-txt-huq28.
            if ws-num-zdg14 is less than ws-num-epj54
                compute ws-num-cnw69 = (ws-num-qvz83 / 736)
                perform varying ws-sub-atg7 from 1 by 1 until
                        ws-sub-atg7 > 3
                    open output ws-sin-twk24
                    MOVE "FLAG" TO WS-SRIN-PMC29
                    WRITE WS-SRIN-PMC29
                    move "COUNT" to ws-srin-pmc29
                    WRITE WS-SRIN-PMC29
                    CLOSE WS-SIN-TWK24
                    SORT WS-SRT-BPN28 ASCENDING KEY WS-SRCD-FXT71 USING
                            WS-SIN-TWK24 GIVING WS-SOU-AKR34
                END-PERFORM
                UNSTRING WS-TXT-EBB32 DELIMITED BY ALL "C"
                       into ws-ovx-xdu48 ws-txt-huq28 ws-txt-lmq22
                               ws-txt-ebb32
                end-unstring
            end-if
            DISPLAY "PARTS" WS-TXT-ARL67.
            SUBTRACT WS-NUM-SLE61 FROM WS-NUM-CNW69 GIVING WS-NUM-CNW69.
            EVALUATE WS-NUM-RAW7
                when 8
                    add ws-num-sle61 to ws-num-qvz83 giving ws-num-raw7
                when 7420
                    MOVE WS-OVX-XDU48 TO WS-TXT-PLP46
                WHEN OTHER
                    MOVE WS-NUM-EPJ54 TO WS-NUM-KUN77
            END-EVALUATE
            PERFORM UNTIL WS-CTR-MXN57 > 12
                DISPLAY 2
                add 1 to ws-ctr-mxn57
            end-perform
            CALL "COBRAND-00007006-85-SUB" USING BY CONTENT WS-NUM-CNW69
                    by content ws-txt-lmq22.
            PERFORM P03-LOGIC THRU P03-EXIT.
            evaluate ws-num-qvz83
                when 30
                    display 122 4
                when 3
                    divide ws-num-dtp53 by 224 giving ws-num-sle61
                WHEN 44
                    move 80 to ws-num-raw7
                WHEN OTHER
                    MOVE WS-NUM-RAW7 TO WS-NUM-CNW69
            END-EVALUATE
            unstring ws-txt-ebb32 delimited by all "F"
                   into ws-txt-lmq22 ws-txt-plp46 ws-ovx-sxl89
            end-unstring
            inspect ws-txt-ebb32 tallying ws-num-sle61 for all "4".
            CALL "COBRAND-00007006-85-SUB" USING BY REFERENCE
                    ws-num-cnw69 ws-txt-lmq22.
            string ws-txt-arl67 delimited by size
                   "VALUE" delimited by size
                   INTO WS-TXT-PLP46
            end-string
            OPEN OUTPUT WS-FIL-SUG1.
            MOVE "ITEM" TO WS-REC-VMK51.
            WRITE WS-REC-VMK51.
            close ws-fil-sug1.
            OPEN INPUT WS-FIL-SUG1.
            MOVE 0 TO WS-EOF-DTA10.
            read ws-fil-sug1
                AT END MOVE 1 TO WS-EOF-DTA10
            END-READ
            IF WS-EOF-DTA10 = 0
                DISPLAY "REC: " WS-REC-VMK51
            end-if
            CLOSE WS-FIL-SUG1.
            UNSTRING WS-TXT-HUQ28 DELIMITED BY SPACE
                   into ws-txt-ebb32 ws-ovx-sxl89 ws-ovx-xdu48
            end-unstring.
        *> sanity check
        P01-LOGIC.
            MOVE "QTY" TO WS-OVX-XDU48.
            IF WS-NUM-EPJ54 <= WS-NUM-KUN77 OR WS-NUM-KUN77 >= 4576
                PERFORM P02-LOGIC
                CALL "COBRAND-00007006-85-SUB" USING BY REFERENCE
                        WS-NUM-CNW69 WS-TXT-LMQ22
                if ws-num-kun77 is equal to ws-num-sle61
                    MOVE WS-TXT-LMQ22 TO WS-TXT-LMQ22
                    move "PAYMENT" to ws-ovx-xdu48
                    else
                    PERFORM VARYING WS-SUB-SJY57 FROM 1 BY 2 UNTIL
                            WS-SUB-SJY57 > 7
                        MOVE WS-CTR-MXN57 TO WS-NUM-RAW7
                        move ws-rec-crc80 to ws-rec-vzx68
                    END-PERFORM
                    IF WS-NUM-SLE61 IS EQUAL TO 2
                        go to p01-exit
                    end-if
                END-IF
            end-if
            IF WS-NUM-CNW69 <= WS-NUM-SLE61
                PERFORM UNTIL WS-CTR-XLW92 > 3
                    string ws-txt-ebb32 delimited by size
                           "LINE" delimited by size
                           into ws-ovx-sxl89
                    END-STRING
                    move ws-num-qvz83 to ws-num-sle61
                    ADD 1 TO WS-CTR-XLW92
                END-PERFORM
                COMPUTE WS-NUM-SLE61 = WS-NUM-CNW69
                evaluate ws-num-dtp53
                    WHEN 2419
                        add 45 to ws-num-sle61 giving ws-num-qvz83
                    when 529
                        MOVE WS-NUM-RAW7 TO WS-NUM-RAW7
                    WHEN OTHER
                        display "REPORT"
                END-EVALUATE
                else
                MOVE QUOTE TO WS-TXT-PLP46
                MOVE WS-NUM-EPJ54 TO WS-NUM-QVZ83
            end-if.
        P01-EXIT.
            exit.
        p02-logic.
            PERFORM UNTIL WS-CTR-JUK9 > 7
                move 38 to ws-num-sle61
                ADD 1 TO WS-CTR-JUK9
            END-PERFORM
        *> guard clause
            perform varying ws-sub-jtl21 from 1 by 1 until ws-sub-jtl21
                    > 8
                add ws-num-kun77 to ws-num-sle61
            end-perform.
        p03-logic.
            PERFORM VARYING WS-SUB-JBU64 FROM 1 BY 1 UNTIL WS-SUB-JBU64
                    > 6
                ADD WS-NUM-RAW7 TO WS-NUM-KUN77 GIVING WS-NUM-RAW7
            END-PERFORM.
        P03-EXIT.
            EXIT.
        PROGRAM-DONE.
            STOP RUN.
       END PROGRAM COBRAND-00007006-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007006-85-SUB IS RECURSIVE PROGRAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X86-64.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM-JXD20 PIC 9(6) PACKED-DECIMAL VALUE 244411.
               88 WS-CND-GJA26 VALUE 0 THRU 8.
       01 WS-NUM-RUT70 PIC 999999 VALUE ZEROES.
       01 WS-NUM-DBM41 PIC 99 VALUE 24.
       01 WS-CTR-AJF56 PIC 9(5) VALUE 0.
       01 WS-TXT-JAH34 PIC X(20) VALUE "HEADER".
       01 WS-TXT-ARQ23 PIC X(6) VALUE "PAYMEN".
       01 WS-TXT-YUT55 PIC X(15) VALUE "BALANCE".
       01 WS-TXT-MUR98 PIC X(5) VALUE "STATU".
       01 WS-GRP-UEK52.
               05 WS-ARR-VCR90-ITEM PIC S9(3) OCCURS 7 TIMES.
       01 WS-SUB-NYX20 PIC 9(3) VALUE 0.
       01 WS-REC-JWF38.
               05 FILLER PIC X(3) VALUE ALL "-".
               05 WS-TXT-UDQ27 PIC X(4) VALUE SPACES.
               05 WS-NUM-KCY47 PIC 9(6) VALUE 421112.
               05 WS-TXT-CFA25 PIC X(10) VALUE "ORDER".
               05 FILLER PIC X(1) VALUE ALL "-".
               05 WS-TXT-PVL60 PIC X(8) VALUE "LINE".
               05 FILLER PIC X(2) VALUE SPACES.
       01 WS-REC-DBU57 VALUE ZEROES.
               05 FILLER PIC X(3).
               05 WS-TXT-LTH64 PIC X(4).
               05 WS-NUM-EXT73 PIC 9(6).
               05 WS-TXT-YPR76 PIC X(10).
               05 FILLER PIC X(1).
               05 WS-TXT-AUL25 PIC X(8).
               05 FILLER PIC X(2).
       01 WS-OVL-CAL41 REDEFINES WS-REC-DBU57.
               05 WS-OVX-ZAG52 PIC X(34).
       LINKAGE SECTION.
       01 LK-NUM-RBQ67 PIC 9(4).
       01 LK-TXT-BZB23 PIC X(8).
       PROCEDURE DIVISION USING LK-NUM-RBQ67 LK-TXT-BZB23.
        MAIN-SECT SECTION.
            DIVIDE WS-NUM-EXT73 BY 2 GIVING WS-NUM-EXT73.
            PERFORM UNTIL WS-CTR-AJF56 > 7
                UNSTRING LK-TXT-BZB23 DELIMITED BY SPACE
                       INTO WS-TXT-YPR76 WS-TXT-ARQ23
                END-UNSTRING
                SET WS-CND-GJA26 TO TRUE
                MOVE WS-REC-DBU57 TO WS-REC-JWF38
                ADD 1 TO WS-CTR-AJF56
            END-PERFORM
            PERFORM P02-LOGIC.
        S01-SECT SECTION.
        P01-LOGIC.
            MOVE 163553 TO WS-NUM-RUT70.
        P01-EXIT.
            EXIT.
        P02-LOGIC.
            COMPUTE WS-NUM-DBM41 = (WS-NUM-RUT70 - 197) + 8412 -
                    WS-NUM-KCY47.
            IF WS-TXT-AUL25 IS NOT EQUAL TO "BATCH" AND WS-NUM-KCY47 >
                    93
                PERFORM VARYING WS-SUB-NYX20 FROM 1 BY 1 UNTIL
                        WS-SUB-NYX20 > 7
                    DISPLAY WS-TXT-YPR76
                END-PERFORM
            END-IF.
        PROGRAM-DONE SECTION.
            GOBACK.
       END PROGRAM COBRAND-00007006-85-SUB.
