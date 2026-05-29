create database librarydb;
\c librarydb;

-- Library Management System Project 2

-- Create Branch aable
-- branch_id, manager_id, branch_address, contact_no
drop table if exists branch cascade;
create table branch(
    branch_id varchar(10) primary key,
    manager_id varchar(10),
    branch_address varchar(50),
    contact_no bigint
);

--Create Employees table
drop table if exists employees cascade;
create table employees (
    emp_id varchar(10) primary key,
    emp_name varchar(100),
    position varchar(50),
    salary int,
    branch_id varchar(10)
);

--Create books table
create type status_options as enum ('yes', 'no');
drop table if exists books cascade;
create table books(
    isbn varchar(20) primary key,
    book_title varchar(75),
    category varchar(20),
    rental_price float,
    status status_options, 
    author text,
    publisher text
);

-- Create members table
drop table if exists members cascade;
create table members(
    member_id varchar(10) primary key,
    member_name varchar(20),
    member_address text,
    reg_date date
);


-- Create Issued Status table
drop table if exists issued_status cascade;
create table issued_status(
    issued_id varchar(10) primary key,
    issued_member_id varchar(10), --FK
    issued_book_name varchar(100),
    issued_date date,
    issued_book_isbn varchar(20), --FK
    issued_emp_id varchar(10) --FK
);

--Create Return Status table
drop table if exists return_status cascade;
create table return_status(
    return_id varchar(10) primary key,
    issued_id varchar(10),
    return_book_name varchar(100),
    return_date date,
    return_book_isbn varchar(20) 
);


-- Foreign Keys and Constraints
alter table issued_status
add constraint fk_members
foreign key (issued_member_id)
references members(member_id);

alter table issued_status
add constraint fk_books
foreign key (issued_book_isbn)
references books(isbn);

alter table issued_status
add constraint fk_employees
foreign key (issued_emp_id)
references employees(emp_id);

alter table employees
add constraint fk_branch
foreign key (branch_id)
references branch(branch_id);

alter table return_status
add constraint fk_issued_status
foreign key (issued_id)
references issued_status(issued_id);

--alter table return_status
--add constraint fk_books
--foreign key (return_book_isbn)
--references books(isbn);

\copy branch from 'branch.csv' with (format csv, header true);
\copy books from 'books.csv' with (format csv, header true);
\copy employees from 'employees.csv' with (format csv, header true);
\copy members from 'members.csv' with (format csv, header true);
\copy issued_status from 'issued_status.csv' with (format csv, header true);

-- Duplicates not allowed from return status dataset
create temporary table temp_return_status( 
    return_id varchar(10) primary key,
    issued_id varchar(10),
    return_book_name varchar(100),
    return_date date,
    return_book_isbn varchar(20) 
);
\copy temp_return_status from 'return_status.csv' with (format csv, header true);

insert into return_status
select *
from temp_return_status t
where exists (
    select issued_id
    from issued_status i
    where i.issued_id = t.issued_id
);

-- check tables
select * from books;
select * from branch;
select * from employees;
select * from members;
select * from issued_status;
select * from return_status;


-- Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

insert into books(
    isbn,
    book_title,
    category,
    rental_price,
    status,
    author,
    publisher
)
values (
    '978-1-60129-456-2',
    'To Kill a Mockingbird',
    'Classic',
    6.00,
    'yes',
    'Harper Lee',
    'J.B. Lippincott & Co.'
);
select * from books;

--Task 2: Update an Existing Member's Address
update members
set member_address = '125 Main St'
where member_id = 'C101';
select * from members;

--Task 3: Delete a Record from the Issued Status Table -- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.
delete from issued_status
where issued_id = 'IS121';
select * from issued_status;

-- Task 4: Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E101'.

select issued_emp_id, issued_book_isbn, issued_book_name, issued_date from issued_status
where issued_emp_id = 'E101';

-- Task 5: List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one book.
select 
    issued_emp_id,
    count(issued_id) as total_books_issued
from issued_status
group by issued_emp_id
having count(issued_id)> 1;

--CTAS
--Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**

drop table if exists book_cnts;
create table book_cnts
as
select 
    b.isbn,
    b.book_title,
    count(ist.issued_id) as no_issued
from books as b
join
issued_status as ist
on ist.issued_book_isbn = b.isbn
group by 1, 2;

select * from book_cnts;

--Task 7 Retrieve all books in a specific category:
select * from books
where category = 'Classic';

--Task 8: Find total rental income by category
select 
    b.category, 
    sum(b.rental_price),
    count(*)
from books as b
inner join
issued_status as ist
on ist.issued_book_isbn = b.isbn
group by 1;

--Task 9 List members who registered in last 180 days:
select * from members
where reg_date >= current_date - interval '180 days';

insert into members
(
    member_id,
    member_name,
    member_address,
    reg_date
)
values
('C120', 'sam', '145 Main St', '2026-04-09'),
('C121', 'john', '133 Main St', '2026-05-05');

--Task 10 List Employees with their branch manager's name and their branch details:
select * from employees;
select e.*, b.manager_id, e2.emp_name as manager
from employees as e
join branch as b
on b.branch_id = e.branch_id
join employees as e2
on b.manager_id = e2.emp_id;
 
--Task 11 Create a table of books with rental price above a certai threshold:
create table expensive_books as
select * from books
where rental_price > 7;
select * from expensive_books;

--Task 12 Retrieve the List of Books not yet returned
select 
    distinct ist.issued_book_name
from issued_status as ist
left join return_status as rs
on ist.issued_id = rs.issued_id
where rs.return_id is null;

-- Inserting data for further queries
INSERT INTO issued_status(issued_id, issued_member_id, issued_book_name, issued_date, issued_book_isbn, issued_emp_id)
VALUES
('IS151', 'C118', 'The Catcher in the Rye', CURRENT_DATE - INTERVAL '24 days',  '978-0-553-29698-2', 'E108'),
('IS152', 'C119', 'The Catcher in the Rye', CURRENT_DATE - INTERVAL '13 days',  '978-0-553-29698-2', 'E109'),
('IS153', 'C106', 'Pride and Prejudice', CURRENT_DATE - INTERVAL '7 days',  '978-0-14-143951-8', 'E107'),
('IS154', 'C105', 'The Road', CURRENT_DATE - INTERVAL '32 days',  '978-0-375-50167-0', 'E101');

ALTER TABLE return_status
ADD Column book_quality VARCHAR(15) DEFAULT('Good');

UPDATE return_status
SET book_quality = 'Damaged'
WHERE issued_id 
    IN ('IS112', 'IS117', 'IS118');
SELECT * FROM return_status;

update return_status
set return_book_name = null,
    return_book_isbn = null
where return_id != 'IS138';

/*
Task 13: Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 30-day return period). Display the member's_id, member's name, book title, issue date, and days overdue.)
*/

--issued_status == members == books == return_status
--filter books which is returned
--overdue > 30 days

select 
    ist.issued_member_id, 
    m.member_name,
    bk.book_title,
    ist.issued_date,
   -- rs.return_date,
    current_date - issued_date as overdues_days
from issued_status as ist
inner join members as m
on m.member_id = ist.issued_member_id
inner join books as bk
on bk.isbn = ist.issued_book_isbn
left join return_status as rs
on rs.issued_id = ist.issued_id
where rs.return_date is null
    and (current_date - ist.issued_date) > 30
order by 1;

/*
Task 14: Update Book Status on Return
Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).
 */

select * from books;
select * from return_status;

-- Manual way
select * from issued_status
where issued_book_isbn = '978-0-375-41398-8';
select * from return_status
where issued_id = 'IS134';

-- Then we can insert in return status and update the books table. But all this wrong process.

-- Store Procedure
create or replace procedure add_return_records(
    p_return_id varchar(10),
    p_issued_id varchar(10),
    p_book_quality varchar(15)
)
language plpgsql
as $$

declare
    v_isbn varchar(20);
    v_book_name varchar(75);

begin
    --all your logic and code
    --inserting tnto return_status based on user_input
    insert into return_status(return_id, issued_id, return_date, book_quality)
    values
    (p_return_id, p_issued_id, current_date, p_book_quality);
select issued_book_isbn, issued_book_name
    into v_isbn, v_book_name
    from issued_status
    where issued_id = p_issued_id;

    update books
    set status = 'yes'
    where isbn = v_isbn;

    raise notice 'Thank you for returning the book %',  v_book_name;

end;
$$;

--Test Function add_return_records
call add_return_records()

select * from books
where isbn = '978-0-375-41398-8';

select * from issued_status
where issued_book_isbn = '978-0-375-41398-8';
select * from return_status
where issued_id = 'IS134';

call add_return_records('RS138','IS134', 'Good');

select * from books;

update books 
set status = 'no'
where isbn = '978-0-375-50167-0';

select * from issued_status
where issued_book_isbn = '978-0-375-50167-0';

call add_return_records('RS139','IS154', 'Good');

/*
Task 15: Branch Performance Report
Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.
 */

select * from branch;
select * from issued_status;
select * from employees;
select * from books;
select * from return_status;

create table branch_reports as
select 
    br.branch_id,
    br.manager_id,
    count(ist.issued_id) as num_books_issued,
    count(rs.return_id) as num_books_returned,
    sum(bk.rental_price) as total_rental_price
from issued_status as ist
join employees as e
    on ist.issued_emp_id = e.emp_id
join branch as br
    on e.branch_id = br.branch_id
left join return_status as rs
    on ist.issued_id = rs.issued_id
join books as bk
    on ist.issued_book_isbn = bk.isbn
group by 1, 2;

select * from branch_reports;

/*
Task 16: CTAS: Create a Table of Active Members
Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.
 */

select * from issued_status;
select * from members;

--Join way
select
    m.member_id,
    ist.issued_date,
    count(ist.issued_id) as num_books_issued
from members as m
join issued_status as ist
    on m.member_id = ist.issued_member_id
where ist.issued_date >= current_date - interval '2 months'
group by 1, 2;

--Right Way
create table active_members as
    select * from members
    where member_id in  (
        select distinct issued_member_id
        from issued_status
        where (
            issued_date >= current_date - interval '2 months'  
        )
    );

select * from active_members;

/*
k 17: Find Employees with the Most Book Issues Processed
Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.
 */

select * from branch;
select * from issued_status;
select * from employees;

explain analyse
    select
        e.emp_name,
        br.*,
        count(ist.issued_id) as num_issued
    from employees as e
    join issued_status as ist
        on ist.issued_emp_id = e.emp_id
    join branch as br
        on br.branch_id = e.branch_id
    group by 1, 2
    order by count(ist.issued_id) desc;

/*
Task 18: Identify Members Issuing High-Risk Books
Write a query to identify members who have issued books more than twice with the status "damaged" in the books table. Display the member name, book title, and the number of times they've issued damaged books.
 */

select * from books;
select * from members;
select * from issued_status;
select * from return_status;

select
    m.member_name,
    ist.issued_book_name,
    count(ist.issued_id) as num_books_issued
from issued_status as ist
join return_status as rs
    on rs.issued_id = ist.issued_id
join members as m
    on m.member_id = ist.issued_member_id
where rs.book_quality = 'Damaged'
    and count(ist.issued_id) > 2
group by 1, 2;

/*
Task 19: Stored Procedure Objective: Create a stored procedure to manage the status of books in a library system. 
Description: Write a stored procedure that updates the status of a book in the library based on its issuance. The procedure should function as follows: The stored procedure should take the book_id as an input parameter. The procedure should first check if the book is available (status = 'yes'). If the book is available, it should be issued, and the status in the books table should be updated to 'no'. If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.
 */

create or replace procedure issue_book(
    p_issued_id varchar(10),
    p_issued_member_id varchar(10),
    p_issued_book_isbn varchar(20),
    p_issued_emp_id varchar(10)
)
language plpgsql
as $$

declare
    v_status varchar(20);
    v_issued_book_name varchar(100);

begin
    --All logic here
    select
        status,
        book_title
    into v_status, v_issued_book_name
    from books 
    where isbn = p_issued_book_isbn;

    case when v_status = 'yes'
        then 
            insert into issued_status(
                issued_id,
                issued_member_id,
                issued_book_name,
                issued_date,
                issued_book_isbn,
                issued_emp_id
            )
            values (
                p_issued_id,
                p_issued_member_id,
                v_issued_book_name,
                current_date,
                p_issued_book_isbn,
                p_issued_emp_id
            );

            update books
                set status = 'no'
            where isbn = p_issued_book_isbn;

            raise notice 'Book records added successfully for book isbn: %, %', p_issued_book_isbn, v_issued_book_name;
         
        else
            raise notice 'Sorry to inform you the book you have requested is unavailable book_isbn';
    end case;

end;
$$;


select * from books;
select * from issued_status;

select 
    * 
from issued_status
where issued_book_isbn = '978-0-679-77644-3';

call issue_book('IS156', 'C105', '978-0-679-77644-3', 'E110');

