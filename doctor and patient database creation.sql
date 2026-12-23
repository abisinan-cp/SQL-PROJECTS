create database clinic ;
use clinic ;

create table doctors (doctor_id int primary key , doctor_name varchar(50) not null , specialty varchar (50) unique);

insert into doctors values ( 1 , 'dr.peter' , 'cardiology') , (2 , 'dr.bruce wayne' , 'dermatology') , (3,'dr.menon' ,'neurology');

create table patients (patient_id int primary key , patient_name varchar(50) , age int );

insert into patients values (1 , 'asha' , 34) , (2, 'vijay', 52) , (3 , 'gopika' , 21);

describe patients;
select * from patients ;