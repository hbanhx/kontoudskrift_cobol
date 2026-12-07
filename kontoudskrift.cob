       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUSTOMER_JOURNAL.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INPUT-FILE-TRANSACTIONS
           ASSIGN TO "Transaktioner.txt"
           ORGANIZATION IS LINE SEQUENTIAL.
           
           SELECT INPUT-FILE-BANKS
           ASSIGN TO "Banker.txt"
           ORGANIZATION IS LINE SEQUENTIAL.

        *>    SELECT SORT-WORK
        *>    ASSIGN TO "SORT-WORK"
        *>    ORGANIZATION IS LINE SEQUENTIAL.

           SELECT OUTPUT-FILE
           ASSIGN TO "Kontoudskrifter.txt"
           ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD INPUT-FILE-TRANSACTIONS.
       01 INPUT-REC-TRANSACTION.
           COPY "transaction.cpy".
       
       FD INPUT-FILE-BANKS.
       01 INPUT-REC-BANK.
           COPY "bank.cpy".

        *>  SD SORT-WORK-FILE-TRANSACTIONS.
        *>    01 SORT-REC-TRANSACTION.
        *>        COPY "transaction.cpy".

       FD OUTPUT-FILE.
       01 OUTPUT-REC PIC X(300).

         
       WORKING-STORAGE SECTION.
       01 WS-IX PIC 9(6) VALUE 0.
       01 WS-IX-AR PIC 9(6) VALUE 0.

       01 WS-BANKS-AR.
        02 WS-BANK OCCURS 1000 TIMES.
           COPY "bank.cpy".
       
       01 WS-EOF-BANKS PIC X VALUE "N".
       01 WS-EOF-TRANSACTIONS PIC X VALUE "N".

       01 WS-AMOUNT PIC S9(13)V99 VALUE ZEROS.
       01 WS-AMOUNT-DISPLAY PIC -(11)9.99.

       01 WS-AMOUNT-LCY PIC S9(13)V99 VALUE ZEROS.
       01 WS-AMOUNT-LCY-DISPLAY PIC -(11)9.99.

       01 WS-TOTAL-PMT-LCY-IN PIC S9(13)V99 VALUE ZEROS.
       01 WS-TOTAL-PMT-LCY-IN-DISPLAY PIC -ZZZ,ZZZ,ZZZ,ZZ9.99.

       01 WS-TOTAL-PMT-LCY-OUT PIC S9(13)V99 VALUE ZEROS.
       01 WS-TOTAL-PMT-LCY-OUT-DISPLAY PIC -ZZZ,ZZZ,ZZZ,ZZ9.99.

       01 WS-BALANCE-LCY PIC S9(13)V99 VALUE 50000.00.
       01 WS-BALANCE-LCY-DISPLAY PIC -ZZZ,ZZZ,ZZZ,ZZ9.99.

       01 WS-PREV-ACCOUNT PIC X(12) VALUE SPACES.
       01 WS-FIRST PIC X VALUE "Y".
       01 WS-PREV-BANK-NAME PIC X(30) VALUE SPACES.

       PROCEDURE DIVISION.
        *>    SORT SORT-WORK
        *>        ON ASCENDING KEY ACCOUNT-ID
        *>        ON ASCENDING KEY DATETIME
        *>        USING INPUT-FILE-TRANSACTIONS
        *>        GIVING INPUT-FILE-TRANSACTIONS.
           
           
           PERFORM CREATE-AR-WS-BANK

      * Handle transactions and create journals
           OPEN INPUT INPUT-FILE-TRANSACTIONS
           OPEN OUTPUT OUTPUT-FILE
           PERFORM UNTIL WS-EOF-TRANSACTIONS = "Y"

           READ INPUT-FILE-TRANSACTIONS
              AT END
                 MOVE "Y" TO WS-EOF-TRANSACTIONS
              NOT AT END
                 IF ACCOUNT-ID OF INPUT-REC-TRANSACTION
                       NOT = WS-PREV-ACCOUNT
                    IF WS-FIRST = "N"
                       PERFORM WRITE-FOOTER
                    END-IF
   
                    PERFORM WRITE-HEADER
                    MOVE "N" TO WS-FIRST
                    MOVE ACCOUNT-ID OF INPUT-REC-TRANSACTION
                        TO WS-PREV-ACCOUNT
                 END-IF
                  
                 PERFORM CREATE-AMOUNT
                 PERFORM WRITE-TRANSACTION

           END-READ
           END-PERFORM
           IF WS-FIRST = "N"
               PERFORM WRITE-FOOTER
           END-IF
           CLOSE INPUT-FILE-TRANSACTIONS
           CLOSE OUTPUT-FILE
           STOP RUN.


      *::::::::::::::::::: METHODS :::::::::::::::::::::::::::::::::::::
      
      * Read to array 
       CREATE-AR-WS-BANK.
           OPEN INPUT INPUT-FILE-BANKS
           PERFORM UNTIL WS-EOF-BANKS = "Y"
              READ INPUT-FILE-BANKS
                   AT END
                       MOVE "Y" TO WS-EOF-BANKS
                   NOT AT END
                       ADD 1 TO WS-IX-AR
                       MOVE INPUT-REC-BANK TO WS-BANK(WS-IX-AR)
               END-READ
            END-PERFORM
           CLOSE INPUT-FILE-BANKS
           EXIT.
           
       WRITE-HEADER.
      * HANDLE CUSTOMER-NAME
           MOVE SPACES TO OUTPUT-REC
           STRING
               "Kunde: " DELIMITED BY SIZE
               FUNCTION TRIM(CUSTOMER-NAME 
                   OF INPUT-REC-TRANSACTION)
                   DELIMITED BY SIZE
               INTO OUTPUT-REC
           END-STRING
           WRITE OUTPUT-REC

      * HANDLE CUSTOMER-ADDRESS
           MOVE SPACES TO OUTPUT-REC
           STRING
               "Adresse: " 
                   DELIMITED BY SIZE
               FUNCTION TRIM(CUSTOMER-ADDRESS
                   OF INPUT-REC-TRANSACTION)
                   DELIMITED BY SIZE
               INTO OUTPUT-REC
           END-STRING
           WRITE OUTPUT-REC

      * HANDLE BANK-DETAILS
           MOVE 0 TO WS-IX
           PERFORM VARYING WS-IX FROM 1 BY 1 UNTIL WS-IX > WS-IX-AR
              IF REG-NO OF INPUT-REC-TRANSACTION
                 = REG-NO OF WS-BANK(WS-IX)
                 MOVE SPACES TO OUTPUT-REC
                 STRING
                 "Registreringsnummer: " 
                    DELIMITED BY SIZE
                 FUNCTION TRIM(REG-NO OF 
                    WS-BANK(WS-IX))
                    DELIMITED BY SIZE
                 INTO OUTPUT-REC
                 END-STRING
                 WRITE OUTPUT-REC
         
                 MOVE SPACES TO OUTPUT-REC
                 STRING
                 "Bank: " DELIMITED BY SIZE
                 FUNCTION TRIM(BANK-NAME OF 
                    WS-BANK(WS-IX))
                    DELIMITED BY SIZE
                 INTO OUTPUT-REC
                 END-STRING
                 WRITE OUTPUT-REC
      * FOR FOOTER WS-PREV-BANK-NAME
                 MOVE BANK-NAME OF
                    WS-BANK(WS-IX) TO WS-PREV-BANK-NAME
         
                 MOVE SPACES TO OUTPUT-REC
                 STRING
                 "Bankadresse: " 
                    DELIMITED BY SIZE
                 FUNCTION TRIM(BANK-ADDRESS OF 
                    WS-BANK(WS-IX))
                    DELIMITED BY SIZE
                 INTO OUTPUT-REC
                 END-STRING
                 WRITE OUTPUT-REC
         
                 MOVE SPACES TO OUTPUT-REC
                 STRING
                 "Telefon: " 
                    DELIMITED BY SIZE
                 FUNCTION TRIM(PHONE-NO OF 
                    WS-BANK(WS-IX))
                    DELIMITED BY SIZE
                 INTO OUTPUT-REC
                 END-STRING
                 WRITE OUTPUT-REC
         
                 MOVE SPACES TO OUTPUT-REC
                 STRING
                 "Email: " 
                    DELIMITED BY SIZE
                 FUNCTION TRIM(EMAIL OF 
                    WS-BANK(WS-IX))
                    DELIMITED BY SIZE
                 INTO OUTPUT-REC
                 END-STRING
                 WRITE OUTPUT-REC
         
                 MOVE SPACES TO OUTPUT-REC
                 STRING
                    "Kontoudskrift for kontonr.: " 
                    DELIMITED BY SIZE
                    FUNCTION TRIM(ACCOUNT-ID OF
                    INPUT-REC-TRANSACTION)
                       DELIMITED BY SIZE
                    INTO OUTPUT-REC
                 END-STRING
                 WRITE OUTPUT-REC
         
                 MOVE SPACES TO OUTPUT-REC
                 STRING
                    "Dato Tidspunkt Type Beløb(DKK) "
                    DELIMITED BY SIZE
                    "Beløb(Valuta) Valuta Butik"
                    DELIMITED BY SIZE
                    INTO OUTPUT-REC
                 END-STRING
                 WRITE OUTPUT-REC
         
                 MOVE 0      TO WS-TOTAL-PMT-LCY-IN
                 MOVE 0      TO WS-TOTAL-PMT-LCY-OUT
                 MOVE 50000  TO WS-BALANCE-LCY
         
                 EXIT PERFORM
              END-IF
           END-PERFORM
           EXIT.


       WRITE-FOOTER.
       
           MOVE WS-TOTAL-PMT-LCY-IN
              TO WS-TOTAL-PMT-LCY-IN-DISPLAY
       
           MOVE WS-TOTAL-PMT-LCY-OUT
              TO WS-TOTAL-PMT-LCY-OUT-DISPLAY
       
           MOVE WS-BALANCE-LCY
              TO WS-BALANCE-LCY-DISPLAY
       
           MOVE SPACES TO OUTPUT-REC
           STRING
              "Totalt indbetalt (DKK): "
              DELIMITED BY SIZE
              WS-TOTAL-PMT-LCY-IN-DISPLAY
              DELIMITED BY SIZE
              INTO OUTPUT-REC
           END-STRING
           WRITE OUTPUT-REC
       
           MOVE SPACES TO OUTPUT-REC
           STRING
              "Totalt udbetalt (DKK): "
              DELIMITED BY SIZE
              WS-TOTAL-PMT-LCY-OUT-DISPLAY
              DELIMITED BY SIZE
              INTO OUTPUT-REC
           END-STRING
           WRITE OUTPUT-REC
       
           MOVE SPACES TO OUTPUT-REC
           STRING
              "Saldo (DKK): "
              DELIMITED BY SIZE
              WS-BALANCE-LCY-DISPLAY
              DELIMITED BY SIZE
              INTO OUTPUT-REC
           END-STRING
           WRITE OUTPUT-REC
                
           MOVE SPACES TO OUTPUT-REC
           STRING
              "Med venlig hilsen"
              DELIMITED BY SIZE
              INTO OUTPUT-REC
           END-STRING
           WRITE OUTPUT-REC
       
           MOVE SPACES TO OUTPUT-REC
           STRING
              FUNCTION TRIM(WS-PREV-BANK-NAME)
              DELIMITED BY SIZE
              INTO OUTPUT-REC
           END-STRING
           WRITE OUTPUT-REC
       
           MOVE SPACES TO OUTPUT-REC
           WRITE OUTPUT-REC
       
           EXIT.


      * TRANSACTIONS SECTION
       WRITE-TRANSACTION.

           MOVE WS-AMOUNT TO WS-AMOUNT-DISPLAY
           MOVE WS-AMOUNT-LCY TO WS-AMOUNT-LCY-DISPLAY
       
           MOVE SPACES TO OUTPUT-REC
       
           STRING
              FUNCTION TRIM(
                 DATETIME OF INPUT-REC-TRANSACTION)
              DELIMITED BY SIZE
       
              " " DELIMITED BY SIZE
       
              FUNCTION TRIM(
                 TRANSACTION-TYPE OF INPUT-REC-TRANSACTION)
              DELIMITED BY SIZE
       
              " " DELIMITED BY SIZE
       
              FUNCTION TRIM(WS-AMOUNT-LCY-DISPLAY)
              DELIMITED BY SIZE
       
              " " DELIMITED BY SIZE
       
              FUNCTION TRIM(WS-AMOUNT-DISPLAY)
              DELIMITED BY SIZE
       
              " " DELIMITED BY SIZE
       
              FUNCTION TRIM(
                 CY OF INPUT-REC-TRANSACTION)
              DELIMITED BY SIZE
       
              " " DELIMITED BY SIZE
       
              FUNCTION TRIM(
                 STORE OF INPUT-REC-TRANSACTION)
              DELIMITED BY SIZE
       
              INTO OUTPUT-REC
           END-STRING

           WRITE OUTPUT-REC
           EXIT.


      * HANDLE AMOUNT FOR CALCULATION
       CREATE-AMOUNT.
       
           MOVE FUNCTION NUMVAL(
                 AMOUNT-TEXT OF INPUT-REC-TRANSACTION)
              TO WS-AMOUNT
       
           EVALUATE CY OF INPUT-REC-TRANSACTION
       
              WHEN "USD"
                 COMPUTE WS-AMOUNT-LCY = WS-AMOUNT * 6.8
       
              WHEN "EUR"
                 COMPUTE WS-AMOUNT-LCY = WS-AMOUNT * 7.5
       
              WHEN OTHER
                 MOVE WS-AMOUNT TO WS-AMOUNT-LCY
       
           END-EVALUATE
       
           IF WS-AMOUNT-LCY >= 0
              ADD WS-AMOUNT-LCY TO WS-TOTAL-PMT-LCY-IN
           ELSE
              ADD WS-AMOUNT-LCY TO WS-TOTAL-PMT-LCY-OUT
           END-IF
       
           ADD WS-AMOUNT-LCY TO WS-BALANCE-LCY
       
           EXIT.
