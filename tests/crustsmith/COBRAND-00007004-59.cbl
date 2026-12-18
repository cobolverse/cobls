       identification division.
       PROGRAM-ID. COBRAND-00007004-59.
      *> crustsmith seed=7004
       environment division.
       configuration section.
       special-names.
           class ws-cls-hvq84 is "A" thru "M" "0" thru "9" "-".
       input-output section.
       file-control.
           select ws-fil-bha30 assign to "COBRAND-00007004-59.DAT".
           select ws-srt-txr57 assign to "COBRAND-00007004-59S.SRT".
           select ws-sin-fql77 assign to "COBRAND-00007004-59IN.DAT".
           select ws-sou-ekn33 assign to "COBRAND-00007004-59OUT.DAT".
       data division.
       file section.
       fd ws-fil-bha30.
       01 ws-rec-wrh85 pic x(25).
       sd ws-srt-txr57.
       01 ws-srcd-hns23 pic x(20).
       fd ws-sin-fql77.
       01 ws-srin-awz65 pic x(20).
       fd ws-sou-ekn33.
       01 ws-srout-cut63 pic x(20).
       working-storage section.
       01 ws-num-agq35 binary-char value -74.
               88 ws-cnd-klf83 value 9 thru 17.
       01 ws-num-mjy75 pic 9999 value zeros.
       01 ws-num-wul99 pic 9(7)v99 value 9708715.86.
       01 ws-num-nrg41 binary-short value 3144.
       01 ws-ctr-gsu59 pic 9(5) value 0.
       01 ws-ctr-utv98 pic 9(5) value 0.
       01 ws-ctr-jgy97 pic 9(5) value 0.
       01 ws-ctr-yzh9 pic 9(5) value 0.
       01 ws-txt-vpj1 pic x(8) value low-value.
       01 ws-txt-ujc10 pic x(8) value "PRICE".
       01 ws-grp-nke4.
               05 ws-arr-ywf62-item pic 9(5) occurs 7 times.
       01 ws-sub-ymb84 pic 9(3) value 0.
       01 ws-grp-stp8.
               05 ws-arr-ndd45-item pic s999 occurs 6 times.
       01 ws-sub-vug15 pic 9(3) value 0.
       01 ws-rec-dzx11.
               05 ws-num-rxm65 pic 9(6) value 163220.
               05 filler pic x(2) value spaces.
               05 ws-txt-mkc48 pic x(10) value low-value.
               05 ws-txt-ndd25 pic x(6) value space.
               05 filler pic x(3) value all "-".
       01 ws-rec-sxk50 value zeros.
               05 ws-num-eet90 pic 9(6).
               05 filler pic x(2).
               05 ws-txt-aek6 pic x(10).
               05 ws-txt-qzc61 pic x(6).
               05 filler pic x(3).
       01 ws-ovl-zck78 redefines ws-rec-sxk50.
               05 ws-ovx-yrd10 pic x(4).
               05 ws-ovx-ggu38 pic x(23).
       01 ws-eof-fne43 pic 9 value 0.
       procedure division.
            inspect ws-txt-qzc61 tallying ws-num-rxm65 for all "U".
            perform until ws-ctr-gsu59 > 6
                if ws-num-nrg41 is greater than ws-num-mjy75
                    display ws-txt-qzc61 4
                    compute ws-num-eet90 = ws-num-eet90 - ws-num-nrg41 -
                            ws-num-eet90
                    else
                    add 794 to ws-num-eet90
                end-if
                move ws-txt-ujc10 to ws-txt-qzc61
                add 1 to ws-ctr-gsu59
            end-perform
            string ws-txt-vpj1 delimited by size
                   "QTY" delimited by size
                   into ws-txt-mkc48
            end-string
            open output ws-fil-bha30.
            move "TAX" to ws-rec-wrh85.
            write ws-rec-wrh85.
            close ws-fil-bha30.
            open input ws-fil-bha30.
            move 0 to ws-eof-fne43.
            read ws-fil-bha30
                at end move 1 to ws-eof-fne43
            end-read
            if ws-eof-fne43 = 0
                display "REC: " ws-rec-wrh85
            end-if
            close ws-fil-bha30.
            move ws-rec-dzx11 to ws-rec-sxk50.
            divide ws-ctr-gsu59 by 857 giving ws-num-mjy75.
            perform p02-logic thru p02-exit.
            subtract ws-ctr-gsu59 from ws-num-eet90 giving ws-num-mjy75.
            unstring ws-txt-qzc61 delimited by space
                   into ws-txt-qzc61 ws-txt-ndd25 ws-txt-aek6
            end-unstring
        *> guard clause
            open output ws-sin-fql77.
            move "BATCH" to ws-srin-awz65.
            write ws-srin-awz65.
            move "RATE" to ws-srin-awz65.
            write ws-srin-awz65.
            close ws-sin-fql77.
            sort ws-srt-txr57 ascending key ws-srcd-hns23 using
                    ws-sin-fql77 giving ws-sou-ekn33.
            perform until ws-ctr-utv98 > 5
                evaluate ws-ctr-gsu59
                    when 0
                        move "TRAILER" to ws-ovx-ggu38
                    when 694
                        add ws-num-nrg41 to ws-num-agq35 giving
                                ws-num-rxm65
                    when 7982
                        move ws-ctr-utv98 to ws-num-rxm65
                    when other
                        move 822573 to ws-num-eet90
                end-evaluate
                set ws-cnd-klf83 to true
                add 1 to ws-ctr-utv98
            end-perform
            move "FLAG" to ws-txt-vpj1.
            perform p02-logic thru p02-exit.
        p01-logic.
            if ws-txt-qzc61 is not equal to "ITEM" and ws-num-agq35 =
                    ws-ctr-gsu59
                if ws-txt-ndd25 is not ws-cls-hvq84 and ws-txt-ujc10 is
                        equal to "COUNT"
                    compute ws-num-wul99 = ws-ctr-utv98 * ws-num-rxm65 /
                            8
                    subtract ws-num-rxm65 from ws-num-agq35
                end-if
                perform varying ws-sub-ymb84 from 1 by 1 until
                        ws-sub-ymb84 > 7
                    display ws-num-eet90 940
                    if ws-ctr-utv98 > 30
                        perform until ws-ctr-jgy97 > 10
                            string ws-ovx-yrd10 delimited by size
                                   "ITEM" delimited by size
                                   into ws-txt-qzc61
                            end-string
                            move "RUN" to ws-ovx-yrd10
                            add 1 to ws-ctr-jgy97
                        end-perform
                        compute ws-num-mjy75 =
                                ws-arr-ywf62-item(ws-sub-ymb84)
                        unstring ws-txt-mkc48 delimited by all "S"
                               into ws-ovx-yrd10 ws-ovx-ggu38
                                       ws-txt-vpj1
                        end-unstring
                    end-if
                    if ws-ctr-utv98 is greater than 6422 or ws-txt-ndd25
                            is ws-cls-hvq84
                        move ws-ctr-utv98 to ws-num-nrg41
                    end-if
                end-perform
            end-if.
        p02-logic.
            if ws-num-nrg41 is less than 8
                go to p02-exit
            end-if
            compute ws-num-wul99 = ws-num-wul99 - (3 * 1226).
            move "FLAG" to ws-txt-ujc10.
            move ws-rec-sxk50 to ws-rec-dzx11.
            if ws-ctr-gsu59 = ws-ctr-jgy97
                perform varying ws-sub-vug15 from 1 by 2 until
                        ws-sub-vug15 > 6
                    add ws-arr-ndd45-item(ws-sub-vug15) to ws-num-agq35
                end-perform
                else
                if ws-num-mjy75 is greater than ws-num-eet90
                    perform until ws-ctr-yzh9 > 3
                        display ws-num-mjy75
                        add 1 to ws-ctr-yzh9
                    end-perform
                end-if
            end-if
            evaluate ws-num-wul99
                when 46
                    move 7254236.12 to ws-num-wul99
                when 7982
                    move "DETA" to ws-ovx-yrd10
                when 9504
                    add ws-ctr-gsu59 ws-num-eet90 to ws-num-rxm65
                when other
                    display 5
            end-evaluate
            move ws-ovx-ggu38 to ws-txt-ujc10.
        p02-exit.
            exit.
        program-done.
            goback.
