       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007005-33.
      *> crustsmith seed=7005
       environment division.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WS-FIL-LZE50 ASSIGN TO "COBRAND-00007005-33.DAT".
           select ws-srt-vcz70 assign to "COBRAND-00007005-33S.SRT".
           select ws-sin-xyz94 assign to "COBRAND-00007005-33IN.DAT".
           select ws-sou-llh53 assign to "COBRAND-00007005-33OUT.DAT".
       data division.
       file section.
       FD WS-FIL-LZE50.
       01 ws-rec-plw68 pic x(27).
       sd ws-srt-vcz70.
       01 WS-SRCD-VZJ10 PIC X(20).
       FD WS-SIN-XYZ94.
       01 WS-SRIN-LMH86 PIC X(20).
       FD WS-SOU-LLH53.
       01 ws-srout-xwv31 pic x(20).
       working-storage section.
       01 ws-num-dmr84 binary-long value -559056541.
               88 ws-cnd-knw51 value 65.
       01 WS-NUM-SPJ87 PIC 9(5)V99 VALUE 45038.02.
       01 WS-NUM-HYC67 PIC 9(7)V9 VALUE 4484093.3.
       01 ws-num-ncu34 pic 99999 value 24311.
       01 ws-num-pfs88 pic s9(2) value 54.
       01 WS-CTR-LSX40 PIC 9(5) VALUE 0.
       01 ws-ctr-qvk83 pic 9(5) value 0.
       01 ws-ctr-xpg30 pic 9(5) value 0.
       01 WS-TXT-CXU91 PIC X(10) VALUE "PRICE".
       01 ws-txt-pge70 pic x(15) value "SUM".
       01 ws-grp-rvr89.
               05 ws-row-nru76 occurs 3 times.
                  10 WS-ARR-BCF97-ITEM PIC 999.
                  10 FILLER PIC X(3).
       01 ws-sub-ybb36 pic 9(3) value 0.
       01 WS-GRP-NUF22.
               05 WS-NUM-YEA88 PIC 9999V999 VALUE 1657.611.
               05 ws-red-rdb33 redefines ws-num-yea88 pic x(7).
       01 ws-rec-ean87.
               05 WS-TXT-PYG55 PIC X(6) VALUE "TOTAL".
               05 filler pic x(3) value spaces.
               05 ws-num-vdt14 pic 9(3) value 509.
       01 WS-REC-XGX75 VALUE ZEROS.
               05 WS-TXT-UDG32 PIC X(6).
               05 filler pic x(3).
               05 ws-num-kez15 pic 9(3).
       01 WS-OVL-BHK26 REDEFINES WS-REC-XGX75.
               05 ws-ovx-bbg27 pic x(12).
       01 ws-eof-axr47 pic 9 value 0.
       procedure division.
            IF WS-NUM-SPJ87 > 0
                PERFORM UNTIL WS-CTR-LSX40 > 10
                    MOVE WS-NUM-NCU34 TO WS-NUM-HYC67
                    add 1 to ws-ctr-lsx40
                END-PERFORM
            END-IF
            ADD WS-NUM-DMR84 WS-NUM-YEA88 TO WS-NUM-SPJ87.
            EVALUATE WS-NUM-HYC67
                WHEN 74
                    DIVIDE WS-CTR-LSX40 BY 191 GIVING WS-NUM-YEA88
                WHEN 3397
                    move 30 to ws-num-pfs88
                WHEN OTHER
                    DISPLAY 26
            END-EVALUATE
        *> fuzz surface
            string ws-txt-pge70 delimited by size
                   "LINE" DELIMITED BY SIZE
                   into ws-txt-udg32
            end-string
            perform varying ws-sub-ybb36 from 1 by 1 until ws-sub-ybb36
                    > 3
                PERFORM P04-LOGIC
            end-perform
            inspect ws-txt-pyg55 tallying ws-num-vdt14 for all "3".
            SET WS-CND-KNW51 TO TRUE.
            UNSTRING WS-TXT-CXU91 DELIMITED BY ALL "R"
                   into ws-txt-pyg55 ws-ovx-bbg27 ws-red-rdb33
            END-UNSTRING
            COMPUTE WS-NUM-NCU34 = 764 + 9 * WS-NUM-KEZ15 / 96.
            CALL "COBRAND-00007005-33-SUB" USING BY REFERENCE
                    ws-num-kez15.
            display 978 52.
            OPEN OUTPUT WS-SIN-XYZ94.
            MOVE "PAYMENT" TO WS-SRIN-LMH86.
            WRITE WS-SRIN-LMH86.
            MOVE "PAYMENT" TO WS-SRIN-LMH86.
            write ws-srin-lmh86.
            CLOSE WS-SIN-XYZ94.
            sort ws-srt-vcz70 ascending key ws-srcd-vzj10 using
                    WS-SIN-XYZ94 GIVING WS-SOU-LLH53.
            MOVE WS-REC-XGX75 TO WS-REC-EAN87.
            if ws-num-vdt14 <= 3 and ws-num-pfs88 < ws-num-yea88
                move ws-ovx-bbg27 to ws-txt-pyg55
                STRING WS-OVX-BBG27 DELIMITED BY SIZE
                       "LINE" DELIMITED BY SIZE
                       into ws-red-rdb33
                END-STRING
                PERFORM UNTIL WS-CTR-QVK83 > 12
                    MOVE 5302418.4 TO WS-NUM-HYC67
                    move "AMOUNT" to ws-txt-pyg55
                    add 1 to ws-ctr-qvk83
                END-PERFORM
            end-if.
        P01-LOGIC.
            evaluate ws-num-yea88
                when 20
                    SUBTRACT WS-NUM-KEZ15 FROM WS-NUM-KEZ15 GIVING
                            ws-num-kez15
                WHEN 85
                    DIVIDE 603 BY 12 GIVING WS-NUM-DMR84
                when other
                    DIVIDE WS-CTR-QVK83 BY 918 GIVING WS-NUM-PFS88
                            remainder ws-num-hyc67
            end-evaluate
            OPEN OUTPUT WS-FIL-LZE50.
            MOVE "RECORD" TO WS-REC-PLW68.
            write ws-rec-plw68.
            close ws-fil-lze50.
            open input ws-fil-lze50.
            move 0 to ws-eof-axr47.
            READ WS-FIL-LZE50
                AT END MOVE 1 TO WS-EOF-AXR47
            END-READ
            if ws-eof-axr47 = 0
                DISPLAY "REC: " WS-REC-PLW68
            END-IF
            close ws-fil-lze50.
            OPEN OUTPUT WS-FIL-LZE50.
            move "COUNT" to ws-rec-plw68.
            write ws-rec-plw68.
            close ws-fil-lze50.
            OPEN INPUT WS-FIL-LZE50.
            MOVE 0 TO WS-EOF-AXR47.
            read ws-fil-lze50
                at end move 1 to ws-eof-axr47
            END-READ
            IF WS-EOF-AXR47 = 0
                display "REC: " ws-rec-plw68
            end-if
            CLOSE WS-FIL-LZE50.
            if ws-num-spj87 <= ws-num-vdt14
                open output ws-sin-xyz94
                move "AMOUNT" to ws-srin-lmh86
                write ws-srin-lmh86
                MOVE "NAME" TO WS-SRIN-LMH86
                WRITE WS-SRIN-LMH86
                move "BATCH" to ws-srin-lmh86
                WRITE WS-SRIN-LMH86
                move "REPORT" to ws-srin-lmh86
                WRITE WS-SRIN-LMH86
                close ws-sin-xyz94
                SORT WS-SRT-VCZ70 ASCENDING KEY WS-SRCD-VZJ10 USING
                        WS-SIN-XYZ94 GIVING WS-SOU-LLH53
            end-if
            DISPLAY "VALUE" WS-OVX-BBG27.
            EVALUATE WS-NUM-PFS88
                WHEN 5
                    display ws-txt-pge70 ws-txt-cxu91
                when 2
                    DISPLAY 7306 WS-NUM-YEA88
                WHEN OTHER
                    MOVE "TRAILE" TO WS-TXT-UDG32
            end-evaluate
            open output ws-fil-lze50.
            move "TAX" to ws-rec-plw68.
            WRITE WS-REC-PLW68.
            CLOSE WS-FIL-LZE50.
            OPEN INPUT WS-FIL-LZE50.
            move 0 to ws-eof-axr47.
            READ WS-FIL-LZE50
                at end move 1 to ws-eof-axr47
            END-READ
            IF WS-EOF-AXR47 = 0
                DISPLAY "REC: " WS-REC-PLW68
            END-IF
            close ws-fil-lze50.
        p02-logic.
            DISPLAY WS-NUM-DMR84.
            move ws-num-kez15 to ws-num-spj87.
            DISPLAY WS-NUM-HYC67.
        p03-logic.
            compute ws-num-yea88 = (298 - ws-ctr-lsx40) + 685 - 6.
            MOVE WS-REC-XGX75 TO WS-REC-EAN87.
            UNSTRING WS-OVX-BBG27 DELIMITED BY ALL "C"
                   INTO WS-TXT-CXU91 WS-TXT-PYG55 WS-RED-RDB33
            END-UNSTRING
            if ws-cnd-knw51
                OPEN OUTPUT WS-SIN-XYZ94
                move "ORDER" to ws-srin-lmh86
                WRITE WS-SRIN-LMH86
                move "BATCH" to ws-srin-lmh86
                write ws-srin-lmh86
                move "ITEM" to ws-srin-lmh86
                write ws-srin-lmh86
                CLOSE WS-SIN-XYZ94
                sort ws-srt-vcz70 ascending key ws-srcd-vzj10 using
                        WS-SIN-XYZ94 GIVING WS-SOU-LLH53
                ELSE
                COMPUTE WS-NUM-YEA88 = (WS-NUM-HYC67 - 10) - 4696 +
                        ws-ctr-qvk83
            END-IF.
        P03-EXIT.
            exit.
        p04-logic.
            PERFORM UNTIL WS-CTR-XPG30 > 2
                inspect ws-txt-pge70 tallying ws-num-spj87 for all "4"
                add 1 to ws-ctr-xpg30
            END-PERFORM
            move "DETAIL" to ws-txt-cxu91.
        program-done.
            stop run.
       END PROGRAM COBRAND-00007005-33.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007005-33-SUB IS RECURSIVE PROGRAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-370.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM-MVL38 BINARY-LONG VALUE -569686239.
               88 WS-CND-DKA31 VALUE 38.
       01 WS-NUM-HSS88 BINARY-DOUBLE VALUE 936800824891130183.
               88 WS-CND-PCK57 VALUE 1 THRU 3.
       01 WS-NUM-BYZ15 BINARY-LONG VALUE 125834415.
       01 WS-CTR-PSD53 PIC 9(5) VALUE 0.
       01 WS-TXT-GYW40 PIC X(6) VALUE "DETAIL".
       01 WS-TXT-TVL51 PIC X(10) VALUE "ACCOUNT".
       01 WS-GRP-XWA81.
               05 WS-ROW-TNR28 OCCURS 10 TIMES.
                  10 WS-ARR-SPK33-ITEM PIC 99999.
                  10 FILLER PIC X(5).
       01 WS-SUB-DFM73 PIC 9(3) VALUE 0.
       01 WS-GRP-LFN34.
               05 WS-NUM-UYN7 PIC 9(2) VALUE 23.
               05 WS-RED-XYS64 REDEFINES WS-NUM-UYN7 PIC X(2).
       LINKAGE SECTION.
       01 LK-NUM-GXQ11 PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM-GXQ11.
            PERFORM VARYING WS-SUB-DFM73 FROM 1 BY 1 UNTIL WS-SUB-DFM73
                    > 10
                MULTIPLY WS-NUM-BYZ15 BY 343 GIVING WS-NUM-MVL38
                COMPUTE WS-NUM-UYN7 = WS-NUM-MVL38 * WS-NUM-BYZ15 *
                        WS-ARR-SPK33-ITEM(WS-SUB-DFM73)
            END-PERFORM
            MOVE "ACCOUNT" TO WS-TXT-TVL51.
            IF WS-NUM-HSS88 = WS-NUM-BYZ15
                SET WS-CND-DKA31 TO TRUE
            END-IF
        *> odd corner
            PERFORM UNTIL WS-CTR-PSD53 > 9
                DISPLAY WS-NUM-BYZ15
                ADD 1 TO WS-CTR-PSD53
            END-PERFORM
            PERFORM P01-LOGIC.
        P01-LOGIC.
            EVALUATE WS-NUM-MVL38
                WHEN 0
                    DISPLAY 7 WS-NUM-HSS88
                WHEN 778
                    ADD WS-CTR-PSD53 TO WS-NUM-MVL38
                WHEN 48
                    MULTIPLY WS-CTR-PSD53 BY WS-CTR-PSD53 GIVING
                            LK-NUM-GXQ11
                WHEN OTHER
                    ADD WS-NUM-UYN7 TO WS-NUM-UYN7
            END-EVALUATE
            INSPECT WS-TXT-GYW40 TALLYING WS-NUM-HSS88 FOR ALL "5".
            PERFORM P03-LOGIC THRU P03-EXIT.
        *> tolerance
            STRING WS-TXT-TVL51 DELIMITED BY SIZE
                   "VALUE" DELIMITED BY SIZE
                   INTO WS-TXT-GYW40
            END-STRING.
        P02-LOGIC.
            DIVIDE LK-NUM-GXQ11 BY 7 GIVING WS-NUM-MVL38.
        P03-LOGIC.
            UNSTRING WS-TXT-TVL51 DELIMITED BY ALL "P"
                   INTO WS-RED-XYS64 WS-TXT-TVL51
            END-UNSTRING
            IF WS-CTR-PSD53 >= 3
                GO TO P03-EXIT
            END-IF.
        P03-EXIT.
            EXIT.
        PROGRAM-DONE.
            EXIT PROGRAM.
       END PROGRAM COBRAND-00007005-33-SUB.
