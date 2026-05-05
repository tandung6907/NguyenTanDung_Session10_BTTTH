use homework_ss10;


-- thao tac 1: thiet ke tang du lieu
create table patients_4 (
    patient_id      varchar(5)      primary key,
    full_name       varchar(100)    not null,
    admission_time  timestamp       default current_timestamp
);

create table vitals_logs (
    log_id          int             auto_increment primary key,
    patient_id      varchar(5)      not null,
    heart_rate      int,
    blood_pressure  varchar(10),                -- vi du: '120/80'
    record_time     timestamp       default current_timestamp,

    constraint fk_tx_patient
        foreign key (patient_id) references patients_4(patient_id),

    constraint chk_tx_heart_rate
        check (heart_rate > 0)
);


-- thao tac 2: toi uu hoa truy van
-- composite index (patient_id, record_time) giup loc nhanh
-- theo tung benh nhan va thoi gian gan nhat
create index idx_vitals_logs on vitals_logs(patient_id, record_time);


-- thao tac 3: xay dung dashboard hien thi
-- - join patients_4 voi vitals_logs
-- - dung coalesce de hien thi 'pending' neu chua co du lieu nhip tim
-- - dung case when de phan loai urgency_level: critical / stable
create or replace view er_dashboard_view as
select
    p.patient_id,
    p.full_name,
    p.admission_time,
    coalesce(cast(v.heart_rate as char), 'pending')  as heart_rate,
    coalesce(v.blood_pressure, 'pending')            as blood_pressure,
    v.record_time,
    case
        when v.heart_rate > 120 or v.heart_rate < 50 then 'critical'
        else 'stable'
    end as urgency_level
from patients_4 p
left join vitals_logs v on p.patient_id = v.patient_id;


-- du lieu mau de kiem thu
insert into patients_4 values
('bn001', 'nguyen van a', default),
('bn002', 'tran thi b',   default),
('bn003', 'le van c',     default);  -- benh nhan chua co du lieu nhip tim

insert into vitals_logs (patient_id, heart_rate, blood_pressure) values
('bn001', 130, '150/90'),   -- critical: heart_rate > 120
('bn002',  45, '90/60'),    -- critical: heart_rate < 50
('bn001',  80, '120/80');   -- stable


-- kiem thu view
-- xem toan bo dashboard
select * from er_dashboard_view;

-- loc benh nhan critical
select * from er_dashboard_view where urgency_level = 'critical';

-- loc benh nhan chua co du lieu (pending)
select * from er_dashboard_view where heart_rate = 'pending';


-- thao tac 4: kiem tra tinh bao mat
-- thu update / insert truc tiep vao view
-- ket qua mong doi: he thong tu choi vi view co left join + case when
-- thu update truc tiep vao view => loi
update er_dashboard_view
set heart_rate = '100'
where patient_id = 'bn001';

-- thu insert truc tiep vao view => loi
insert into er_dashboard_view (patient_id, full_name)
values ('bn004', 'pham thi d');


-- giai thich:
-- view dung left join va computed column (case when, coalesce)
-- nen mysql xac dinh view la "not updatable".
-- moi thay doi du lieu phai thuc hien truc tiep tren bang goc
-- patients_4 hoac vitals_logs de dam bao tinh toan ven du lieu.
