create database ThucHanhKetThucMon;
use ThucHanhKetThucMon;

create table Customers(
customer_id varchar(5) primary key,
full_name varchar(50) not null,
phone_number int not null,
email varchar(50)  unique,
register_date datetime default current_timestamp
);

create table Internet_Packages (
packages_id varchar(5) primary key,
packages_name varchar(50) not null,
max_speed int not null,
Monthly_Fee decimal(15,2) check (Monthly_Fee > 0)
);

create table Subscriptions(
subscription_id varchar(7) primary key,
customer_id varchar(5) not null,
packages_id varchar(5) not null,
start_date date not null,
end_date date not null,
status varchar(25) check ( status in ('Active', 'Expired', 'Cancelled')),
foreign key (customer_id) references Customers (customer_id),
foreign key (packages_id) references Internet_Packages (packages_id) 
);

create table  Support_Tickets (
ticket_id varchar(7) primary key ,
subscription_id varchar(7) not null,
created_date date not null,
issue_content varchar(100) not null,
status varchar(25) check (status in ('Pending', 'Resolved', 'Rejected')),
foreign key (subscription_id) references Subscriptions (subscription_id)
);

create table  Ticket_Processing_Log(
log_id varchar(5) primary key,
ticket_id varchar(7) not null,
action_detail varchar(100) not null,
recorded_at datetime not null,
processor varchar(25) not null,
foreign key (ticket_id) references Support_Tickets (ticket_id)
);


INSERT INTO Customers 
(customer_id, full_name, phone_number, email, register_date)
VALUES
('C001', 'Nguyen Minh Quan', '0901112233', 'quan.nm@gmail.com', '2024-01-10'),
('C002', 'Tran Bao Chau', '0988777666', 'chau.tb@yahoo.com', '2024-04-15'),
('C003', 'Le Hoang Kiet', '0903334455', 'kiet.lh@gmail.com', '2025-03-20'),
('C004', 'Pham Gia Bao', '0355556677', 'bao.pg@outlook.com', '2025-09-01'),
('C005', 'Hoang Minh Thu', '0779998811', 'thu.hm@gmail.com', '2026-02-01');




INSERT INTO Internet_Packages
(packages_id, packages_name, max_speed, monthly_fee)
VALUES
('PKG01', 'Fiber Basic', 100, 250000),
('PKG02', 'Fiber Premium', 300, 500000),
('PKG03', 'Fiber Business', 500, 1200000),
('PKG04', 'Gaming Ultra', 1000, 2000000),
('PKG05', 'Home Economy', 50, 180000);




INSERT INTO Subscriptions
(subscription_id, customer_id, packages_id, start_date, end_date, status)
VALUES
('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
('SUB104', 'C004', 'PKG05', '2025-09-01', '2026-09-01', 'Active'),
('SUB105', 'C005', 'PKG04', '2026-02-01', '2027-02-01', 'Active');



INSERT INTO Support_Tickets
(ticket_id, subscription_id, created_date, issue_content, status)
VALUES
('TIC901', 'SUB102', '2024-06-01', 'Mat ket noi internet', 'Resolved'),
('TIC902', 'SUB103', '2025-05-10', 'Mang cham vao buoi toi', 'Pending'),
('TIC903', 'SUB101', '2024-11-15', 'Loi modem wifi', 'Resolved'),
('TIC904', 'SUB104', '2025-12-20', 'Khong vao duoc mang', 'Rejected'),
('TIC905', 'SUB105', '2026-03-05', 'Yeu cau nang cap modem', 'Pending');


INSERT INTO Ticket_Processing_Log
(log_id, ticket_id, action_detail, recorded_at, processor)
VALUES
('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00:00', 'Staff_01'),
('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00:00', 'Staff_01'),
('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30:00', 'Staff_02'),
('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00:00', 'Staff_03'),
('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30:00', 'Staff_04');


update Internet_Packages
set Monthly_Fee = Monthly_Fee * 1.1
where max_speed > 300;

delete from Ticket_Processing_Log
where Recorded_At <  '2025-01-01' ;

-- PHẦN 2 

-- câu 1
select * from Subscriptions
where status = 'active' and end_date like '2027%';

-- câu 2
select full_name, email from customers
where full_name like '%Hoang%';

-- câu 3 
select* from internet_packages
order by Monthly_Fee DESC 
limit 3
offset 1;

-- PHẦN 3 

-- câu 1
select c. full_name, i. packages_name, s. start_date, st. issue_content from customers c
left join subscriptions s on s. customer_id = c. customer_id
left join internet_packages i on i. packages_id = s. packages_id
left join support_tickets st on st. subscription_id = s. subscription_id;

-- câu 2
select c.*, count(st. status) count_status from customers c
join subscriptions s on s. customer_id = c. customer_id
join support_tickets st on st. subscription_id = s. subscription_id
where st. status = 'Resolved'
group by c. customer_id, c. full_name 
having count(st. status) >= 1;

-- câu 3
select i.*, count(s. subscription_id) count_subscription from internet_packages i 
join subscriptions s on s. packages_id = i. packages_id
group by i. packages_id
order by count(s. subscription_id) DESC 
limit 1;

-- PHẦN 4

-- câu 1
create index  idx_subscription_status_date on Subscriptions (status, start_date);

-- câu 2
create view vw_customer_package_summary 
as
select c. full_name, i. packages_name, count(i.packages_id) count_packages, sum(i. Monthly_Fee) sum_fee
from customers c 
join subscriptions s on s. customer_id = c. customer_id
join internet_packages i on i. packages_id = s. packages_id
where s. status = 'active'
group by c.customer_id;

-- PHẦN 5

-- câu 1
DELIMITER // 
create trigger trg_after_ticket_resolved 
after update on support_tickets
for each row
begin 
if new. status = 'Resolved'  then 
insert into ticket_processing_log (log_id, ticket_id, action_detail, recorded_at, processor)
values 
(CONCAT('L', FLOOR(RAND() * 1000)), new. ticket_id, 'Issue resolved successfully', now(), 'system');
end if;
end //
DELIMITER ;


-- câu 2
DELIMITER //
create trigger trigger_delete 
before delete on subscriptions
for each row
begin 
if old. status = 'active' then 
 signal sqlstate '45000'
	set message_text = 'không thể xóa khi trạng thái đăng kí là ACTIVE';
    END IF;
end //
DELIMITER ;

-- PHẦN 6

-- câu 1
DELIMITER //
create procedure sp_check_package_speed (in p_package_id varchar(5), out p_msg varchar(100))
begin 
if max_speed >= 500 then 
  set p_msg = 'High Speed';
else 
  set p_msg = 'Normal Speed';
end if;
end //
DELIMITER ;





