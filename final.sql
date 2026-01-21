drop database if exists final;
create database final;
use final;


-- Phan 1

create table Students(
	student_id int primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(20) not null,
    balance decimal(10,2) not null default(0) check(balance>=0)
)engine=InnoDB;

create table Student_Profiles(
	profile_id int not null,
    student_id int not null,
    address	varchar(100) not null,
    education_level	varchar(30) not null,
    bio text,
    primary key(profile_id, student_id),
    foreign key(student_id) references Students(student_id)
    on update cascade
    on delete cascade
)engine=InnoDB;

create table Courses(
	course_id int primary key,
    course_name	varchar(50) not null,
    comments text,
    price decimal(10,2) check(price>=0) not null,
    duration_by_hours int not null,
    status enum('Active', 'Inactive')
)engine=InnoDB;

create table Enrollments(
	  enrollment_id	int not null,
      student_id int not null,
      course_id	int not null,
      enrollment_date date default(current_date()) not null,
      status enum('Active', 'Pending', 'Cancelled'),
      primary key(enrollment_id,	student_id,	course_id),
      foreign key(student_id) references Students(student_id)
      on update cascade
      on delete cascade,
      foreign key(course_id) references Courses(course_id)
      on update cascade
      on delete cascade
)engine=InnoDB;

create table Payments(
	payment_id	int not null,
    enrollment_id int not null,
    amount	decimal(10,2) check(amount >0) not null,
    payment_date date default(current_date()) not null,
    payment_method enum('Credit Card','Wallet','Banking','Voucher'),
    primary key(payment_id, enrollment_id),
    foreign key(enrollment_id) references Enrollments(enrollment_id) 
    on update cascade
    on delete cascade
)engine=InnoDB;

insert into Students(student_id,	full_name,	email,	phone,	balance)
values (1,	'Nguyen Van A',	'anv@gmail.com',	'901111111',	5000000),
(2,	'Tran Thi B',	'btt@yahoo.com',	'902222222',	0),
(3,	'Le Van C',	'cle@gmail.com',	'903333333',	1200000),
(4,	'Pham Minh D',	'dpham@hotmail.com',	'904444444',	200000),
(5,	'Hoang Anh E',	'ehoang@gmail.com',	'905555555',	10000000);


insert into Student_Profiles(profile_id,	student_id,	address,	education_level,	bio)
values (101,	1,	'Ha Noi',	'University',	'Yeu thich lap trinh'),
(102,	2,	'Da Nang',	'High School',	'Muon hoc thiet ke'),
(103,	3,	'HCM',	'Master',	'Chuyen gia du lieu'),
(104,	4,	'Can Tho',	'College',	'Nguoi moi bat dau'),
(105,	5,	'Hai Phong',	'PhD',	'Nghien cuu sinh');

insert into Courses(course_id,	course_name,	price,	duration_by_hours,	status)
values (1,	'Fullstack Java',	2000000,	40,	'Active'),
(2,	'Python for Data Science',	1500000,	30,	'Active'),
(3,	'ReactJS Advanced',	1200000,	20,	'Inactive'),
(4,	'Graphic Design Basic',	800000,	15,	'Active'),
(5,	'MySQL Database Master',	500000,	10,	'Active');

insert into Enrollments(enrollment_id,	student_id,	course_id,	enrollment_date,	status)
values (1001,	1,	1,	'2023-10-15',	'Active'),
(1002,	2,	4,	'2023-11-20',	'Active'),
(1003,	1,	2,	'2024-1-5',	'Pending'),
(1004,	3,	5,	'2023-12-12',	'Cancelled'),
(1005,	4,	1,	'2024-1-8',	'Active');

insert into Payments(payment_id,	enrollment_id,	amount,	payment_date,	payment_method)
values (501,	1001,	2000000,	'2023-10-15',	'Banking'),
(502,	1002,	800000,	'2023-11-20',	'Credit Card'),
(503,	1003,	2000000,	'2024-1-5',	'Wallet'),
(504,	1004,	500000,	'2023-12-12',	'Banking'),
(505,	1005,	1,	'2024-1-8',	'Voucher');


update Courses set price = price - price*0.1 where status = 'Inactive';
delete from Enrollments where status = 'Cancelled' and enrollment_date < '2024-01-01';



-- Phan 2

-- cau1:
select course_name, price, duration_by_hours from Courses where price > 1000000 and duration_by_hours > 30;

-- cau2:
select full_name, email from Students where email like '%@gmail.com' and balance > 500000;

-- cau3:
select * from Courses order by price desc limit 3 offset 1;



-- Phan 3

-- cau1:
select s.full_name,  c.course_name, e.enrollment_date, e.status 
from Enrollments e
join Students s on e.student_id = s.student_id
join Courses c on e.course_id = c.course_id
where e.status = 'Active';

-- cau2:
select payment_method, sum(amount) as total from Payments group by payment_method having sum(amount)>2000000;

-- cau3:
select course_name from Courses where course_id not in ( select course_id from Enrollments );




-- Phan 5

-- cau1:
drop trigger if exists trg_after_payment_insert;
delimiter $$
create trigger trg_after_payment_insert 
after insert on Payments
for each row
begin
	update Enrollments set status = 'Active' where enrollment_id = new.enrollment_id;
end $$
delimiter ;



-- cau2:
drop trigger if exists trg_prevent_duplicate_enrollment;
delimiter $$
create trigger trg_prevent_duplicate_enrollment
before insert on enrollments
for each row
begin
    declare v_count int;
    select count(*) into v_count from enrollments
    where student_id = new.student_id and course_id = new.course_id and status in ('pending', 'active');
    if v_count > 0 then
        signal sqlstate '45000' set message_text = 'học viên đã đăng ký khóa học này rồi!';
    end if;
end $$
delimiter ;





-- Phan 6

-- cau1:
drop procedure if exists sp_get_course_revenue;
delimiter $$
create procedure sp_get_course_revenue(in  p_course_id int,out p_total_revenue decimal(10,2))
begin
    declare v_exists int default 0; 
    select count(*) into v_exists from Courses where course_id = p_course_id;
    if (v_exists = 0) then
        set p_total_revenue = 0;
    else
        select coalesce(sum(p.amount), 0) into p_total_revenue from Payments p
        join Enrollments e on e.enrollment_id = p.enrollment_id
        where e.course_id = p_course_id;
    end if;
end $$
delimiter ;

-- cau2:
drop procedure if exists sp_buy_course;
delimiter $$
create procedure sp_buy_course(in p_student_id int,in p_course_id  int,in p_amount decimal(10,2))
begin
    declare v_balance decimal(10,2) default 0;
    declare v_enrollment_id int;
    declare v_payment_id int;
    declare v_student_exists int default 0;
    declare v_course_exists int default 0;
    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;
    
    start transaction;
    select count(*) into v_student_exists from Students where student_id = p_student_id;
    
    if (v_student_exists = 0)  then
       signal sqlstate '45000' set message_text = 'Học viên không tồn tại';
    end if;
    select count(*) into v_course_exists from Courses where course_id = p_course_id;
    if (v_course_exists = 0) then
        signal sqlstate '45000' set message_text = 'Khóa học không tồn tại';
    end if;
    
    select balance into v_balance from Students where student_id = p_student_id for update;
    
    if (v_balance < p_amount) then
        signal sqlstate '45000' set message_text = 'Không đủ số dư';
    end if;
    update Students set balance = balance - p_amount where student_id = p_student_id;
    select coalesce(max(enrollment_id), 1000) + 1 into v_enrollment_id from Enrollments;
    insert into Enrollments(enrollment_id, student_id, course_id, enrollment_date, status)
    values (v_enrollment_id, p_student_id, p_course_id, CURRENT_DATE(), 'Active');
    select coalesce(max(payment_id), 500) + 1 into v_payment_id from Payments;
    insert into Payments(payment_id, enrollment_id, amount, payment_date, payment_method)
    values (v_payment_id, v_enrollment_id, p_amount, CURRENT_DATE(), 'Wallet');
    commit;
end $$
delimiter ;


    
    
    
    
    
    
    
    
    
    
    
