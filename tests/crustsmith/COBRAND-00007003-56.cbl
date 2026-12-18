       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBRAND-00007003-56.
      *> crustsmith seed=7003
       environment division.
       configuration section.
       SPECIAL-NAMES.
           class ws-cls-ghq36 is "A" thru "M" "0" thru "9" "-".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           select ws-fil-djd60 assign to "COBRAND-00007003-56.DAT".
           select ws-srt-xxg60 assign to "COBRAND-00007003-56S.SRT".
           select ws-sin-hgh11 assign to "COBRAND-00007003-56IN.DAT".
           select ws-sou-hvn4 assign to "COBRAND-00007003-56OUT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD WS-FIL-DJD60.
       01 ws-rec-luu85 pic x(25).
       SD WS-SRT-XXG60.
       01 WS-SRCD-EDG56 PIC X(20).
       fd ws-sin-hgh11.
       01 ws-srin-fsd4 pic x(20).
       FD WS-SOU-HVN4.
       01 WS-SROUT-ULF17 PIC X(20).
       WORKING-STORAGE SECTION.
       01 ws-num-dgy28 pic s9(7)v999 value 6939340.548.
       01 WS-NUM-ELB72 PIC 99999 PACKED-DECIMAL VALUE 62209.
               88 WS-CND-FPK59 VALUE 22.
       01 ws-num-hcr54 pic s9(2) value -66.
       01 ws-num-lvp52 pic 9(4) value 8935.
       01 ws-num-fvy30 pic 9(4) value 8259.
       01 WS-NUM-DAM40 BINARY-LONG VALUE 745207111.
       01 WS-NUM-MAD78 PIC 9(8)V9(1) COMP-5 VALUE 94823494.2.
       01 ws-ctr-dah14 pic 9(5) value 0.
       01 ws-ctr-yuq4 pic 9(5) value 0.
       01 WS-CTR-FAM44 PIC 9(5) VALUE 0.
       01 WS-TXT-LGD8 PIC X(8) VALUE "ITEM".
       01 ws-txt-jrp69 pic x(10) value "COUNT".
       01 ws-grp-vna26.
               05 WS-ROW-FGD68 OCCURS 10 TIMES.
                  10 WS-ARR-JAB74-ITEM PIC 9(5)V9.
                  10 FILLER PIC X(4).
       01 WS-SUB-KZP14 PIC 9(3) VALUE 0.
       01 ws-grp-cez78.
               05 WS-ROW-XMB20 OCCURS 8 TIMES.
                  10 ws-arr-tfc49-item pic 999.
                  10 filler pic x(1).
       01 WS-SUB-KQE1 PIC 9(3) VALUE 0.
       01 WS-REC-UJR19.
               05 WS-TXT-BWP90 PIC X(8) VALUE "ORDER".
               05 filler pic x(1) value spaces.
               05 WS-NUM-NSZ4 PIC 9(3) VALUE 777.
       01 WS-REC-KLB13 VALUE ZERO.
               05 ws-txt-ded99 pic x(8).
               05 filler pic x(1).
               05 ws-num-tgj55 pic 9(3).
       01 ws-ovl-mhj32 redefines ws-rec-klb13.
               05 WS-OVX-XUY9 PIC X(12).
       01 WS-EOF-QYQ41 PIC 9 VALUE 0.
       procedure division.
        MAIN-SECT SECTION.
            open output ws-fil-djd60.
            move "FLAG" to ws-rec-luu85.
            WRITE WS-REC-LUU85.
            close ws-fil-djd60.
            OPEN INPUT WS-FIL-DJD60.
            move 0 to ws-eof-qyq41.
            READ WS-FIL-DJD60
                AT END MOVE 1 TO WS-EOF-QYQ41
            end-read
            if ws-eof-qyq41 = 0
                DISPLAY "REC: " WS-REC-LUU85
            END-IF
            close ws-fil-djd60.
            compute ws-num-dgy28 = (546 + ws-num-tgj55 * 93).
            compute ws-num-dam40 = 921 - ws-num-dgy28 * (ws-num-nsz4 /
                    6278).
            add ws-num-fvy30 to ws-num-tgj55.
            IF WS-NUM-FVY30 >= WS-NUM-DGY28 OR WS-NUM-FVY30 >=
                    WS-NUM-MAD78
                PERFORM P01-LOGIC THROUGH P01-EXIT
                MOVE "REPORT" TO WS-TXT-BWP90
                else
                DISPLAY 4588 WS-NUM-MAD78
            END-IF
            PERFORM UNTIL WS-CTR-DAH14 > 3
                compute ws-num-dgy28 = ws-num-mad78 * ws-num-elb72 +
                        WS-NUM-FVY30 - WS-NUM-TGJ55
                string ws-txt-bwp90 delimited by size
                       "ORDER" delimited by size
                       INTO WS-OVX-XUY9
                end-string
                add 1 to ws-ctr-dah14
            END-PERFORM
            SET WS-CND-FPK59 TO TRUE.
            INSPECT WS-TXT-BWP90 TALLYING WS-NUM-DGY28 FOR ALL "U".
            COMPUTE WS-NUM-ELB72 = WS-NUM-ELB72 / 298 * (0 *
                    WS-NUM-TGJ55).
            if not ws-cnd-fpk59 and ws-num-lvp52 >= ws-num-lvp52
                perform s01-sect
                compute ws-num-fvy30 = ws-num-mad78 * ws-num-dam40 / 884
            end-if
            compute ws-num-dam40 = ws-num-dam40 / 2 + 1076 * 8350.
            move ws-rec-klb13 to ws-rec-ujr19.
            OPEN OUTPUT WS-SIN-HGH11.
            move "REPORT" to ws-srin-fsd4.
            write ws-srin-fsd4.
            MOVE "STATUS" TO WS-SRIN-FSD4.
            WRITE WS-SRIN-FSD4.
            CLOSE WS-SIN-HGH11.
            SORT WS-SRT-XXG60 ASCENDING KEY WS-SRCD-EDG56 USING
                    ws-sin-hgh11 giving ws-sou-hvn4.
        S01-SECT SECTION.
        p01-logic.
            MOVE WS-NUM-ELB72 TO WS-NUM-TGJ55.
            multiply ws-num-dam40 by ws-num-mad78.
            MOVE "ACCOUNT" TO WS-TXT-BWP90.
            UNSTRING WS-OVX-XUY9 DELIMITED BY SPACE
                   INTO WS-TXT-DED99 WS-TXT-LGD8
            end-unstring
            EVALUATE WS-NUM-ELB72
                WHEN 67
                    add 57 to ws-num-lvp52
                when 7
                    DISPLAY "TAX"
                WHEN OTHER
                    move ws-num-nsz4 to ws-num-tgj55
            END-EVALUATE
            multiply 99 by ws-num-dam40 giving ws-num-fvy30.
            DISPLAY WS-TXT-DED99 WS-NUM-FVY30.
            perform varying ws-sub-kzp14 from 1 by 1 until ws-sub-kzp14
                    > 10
                move ws-txt-ded99 to ws-txt-lgd8
                ADD WS-ARR-JAB74-ITEM(WS-SUB-KZP14) TO WS-NUM-HCR54
            END-PERFORM
            compute ws-num-dam40 = ((4 - ws-num-nsz4) + ws-num-lvp52 /
                    597).
            OPEN OUTPUT WS-FIL-DJD60.
            move "BALANCE" to ws-rec-luu85.
            WRITE WS-REC-LUU85.
            close ws-fil-djd60.
            open input ws-fil-djd60.
            move 0 to ws-eof-qyq41.
            read ws-fil-djd60
                at end move 1 to ws-eof-qyq41
            END-READ
            if ws-eof-qyq41 = 0
                DISPLAY "REC: " WS-REC-LUU85
            end-if
            CLOSE WS-FIL-DJD60.
            IF WS-NUM-FVY30 > WS-CTR-DAH14 AND WS-NUM-LVP52 >
                    WS-NUM-HCR54
                MOVE WS-REC-UJR19 TO WS-REC-KLB13
                else
                perform until ws-ctr-yuq4 > 10
                    evaluate ws-num-mad78
                        WHEN 5122
                            display ws-num-dam40 0
                        when 1065
                            display ws-txt-lgd8 952
                        when other
                            display ws-num-lvp52
                    END-EVALUATE
                    add 1 to ws-ctr-yuq4
                END-PERFORM
            end-if
            IF WS-NUM-DAM40 IS EQUAL TO 96 OR WS-CTR-YUQ4 <= 66
                DISPLAY 2656 WS-NUM-TGJ55
                perform until ws-ctr-fam44 > 4
                    move ws-ctr-dah14 to ws-num-hcr54
                    ADD 1 TO WS-CTR-FAM44
                end-perform
                ELSE
                perform p02-logic
            end-if.
        P01-EXIT.
            exit.
        p02-logic.
            MOVE 64070 TO WS-NUM-ELB72.
        program-done section.
            GOBACK.
