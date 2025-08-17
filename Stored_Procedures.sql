-- Procedure to issue a book (loan a book to a member).
DELIMITER $$

CREATE PROCEDURE IssueBook(
    IN p_BookID INT,
    IN p_MemberID INT,
    IN p_LoanDate DATE
)
BEGIN
    -- Check if the book is already issued and not yet returned
    IF EXISTS (SELECT 1 FROM Loans 
               WHERE BookID = p_BookID AND ReturnDate IS NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is already issued!';
    ELSE
        INSERT INTO Loans (BookID, MemberID, LoanDate, ReturnDate)
        VALUES (p_BookID, p_MemberID, p_LoanDate, NULL);
    END IF;
END $$

DELIMITER ;

-- Function to calculate how many books a member currently has issued.
DELIMITER $$

CREATE FUNCTION BooksIssuedCount(p_MemberID INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE countBooks INT;
    
    SELECT COUNT(*) INTO countBooks
    FROM Loans
    WHERE MemberID = p_MemberID AND ReturnDate IS NULL;

    RETURN countBooks;
END $$

DELIMITER ;

-- Call Procedure:
CALL IssueBook(1, 2, CURDATE());

-- Use Function
SELECT BooksIssuedCount(2) AS BorrowedBooks;
