DROP DATABASE IF EXISTS StudentDB;
CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

INSERT INTO Course (CourseID, CourseName, Credits) VALUES
('CS101', 'Introduction to Programming', 3),
('DB201', 'Database Systems', 4),
('MGT11', 'Principles of Management', 3),
('ACC01', 'Financial Accounting', 3),
('MAT01', 'Advanced Mathematics', 3);

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
('S00001', 'CS101', 8.5),
('S00001', 'DB201', 7.0),
('S00002', 'CS101', 9.0),
('S00002', 'MAT01', 6.5),
('S00005', 'CS101', 7.5),
('S00005', 'DB201', 9.5),
('S00008', 'MAT01', 8.0),

('S00003', 'MGT11', 8.0),
('S00003', 'MAT01', 7.5),
('S00006', 'MGT11', 5.5),
('S00006', 'ACC01', 6.0),

('S00004', 'ACC01', 9.0),
('S00004', 'MAT01', 4.5),
('S00007', 'ACC01', 7.0),
('S00007', 'MGT11', 8.5);

create or replace view ViewStudentBasic as
select s.studentid,s.fullname,d.deptname
from student as s inner join department as d
on s.deptid = d.deptid;

select * from ViewStudentBasic;

create index idxFullName on student(fullname);

delimiter //
create procedure GetStudentsIT ()
begin
	select s.*,d.deptname
    from student as s inner join department as d
    on s.deptid = d.deptid
    where d.deptname = 'Information Technology';
end
// delimiter ;

call GetStudentsIT();

create or replace view ViewStudentCountByDept as
select d.deptname,count(distinct s.studentid)as TotalStudents
from department as d inner join student as s
on s.deptid = d.deptid
group by d.deptname;

select * from ViewStudentCountByDept
order by TotalStudents desc
limit 1;

delimiter //
create procedure GetTopScoreStudent (
	in varCourseId varchar(6)
)
begin
	select c.coursename,s.fullname,e.score
    from course as c inner join student as s inner join enrollment as e
    on c.courseid = e.courseid and s.studentid = e.studentid
    where c.courseid = varCourseId
    order by e.score desc
    limit 1;
end
// delimiter ;

call GetTopScoreStudent('CS101');

create or replace view ViewITEnrollmentDB as
select s.*,e.score
from student as s inner join department as d inner join course as c inner join enrollment as e
on s.deptid = d.deptid and c.courseid = e.courseid and s.studentid = e.studentid
where e.courseid = 'CS101' and s.deptid = 'IT'
with check option;

delimiter //
create procedure UpdateScoreITDB (
	in varStudentId varchar(6),
	in inNewScore decimal(4,2),
    out p_ann decimal(4,2)
)
begin
	if
    inNewScore > 10 then
    set p_ann = 10;
    update ViewITEnrollmentDB
    set score = 10
    where studentid = varStudentId;
    else
    set p_ann = inNewScore;
    update ViewITEnrollmentDB
    set score = inNewScore
    where studentid = varStudentId;
    end if;
    
    select * from ViewITEnrollmentDB;
end
// delimiter ;
set @ann  = '';
call UpdateScoreITDB('S00001',8.5,@ann);
select @ann as outNewScore;