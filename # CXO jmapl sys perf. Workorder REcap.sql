--1.--------------==work order compliance --------------------------
---- work order compliance ==  No. of Done / [ No. of (Not Yet Started +
--                                                  Scheduled & No Owner + Done + In-
--                                                  progress + Skipped Without Reason +
--                                                  Paused)  ]  
-- production -  (8 , 13, 18,7,12,17 ) //  maintenance - (15, 16,20, 21 )
select wo_occurances.status, count(*) as list 
from wo_occurances 
inner join wo_main on wo_main.id = wo_occurances.wo_main_id
where wo_occurances.start_at::date between  '2025-03-01' and '2025-03-01' 
and wo_main.department_id in  (8 , 13, 18,7,12,17 )  --(15, 16,  20, 21 )  --
group by wo_occurances.status 

select * from wo_occurances where start_at::date =  '2025-03-01' and department_id in  (8 , 13, 18,7,12,17 )  order by id

--BY QA ---Auto skipped take count => skipped 
select count(*) from wo_occurances 
inner join wo_main on wo_main.id = wo_occurances.wo_main_id
where wo_occurances.start_at::date between   '2025-03-01' and '2025-03-31' 
and wo_main.department_id in  (8 , 13, 18,7,12,17 )
and skipped_type = 'auto'

---2.--------------------------------- on time complettion % --=Completed WO within time Duration / Total completed Wo of total Wo  * 100------------------------
--- 8 13 18 Production =7 12 17
--- 15 16 (CCM Mech and Elec)
--- 20 21 (RM Mech and Elec)
--- 24  (Furnace Quality)
--- 23 (RM Quality)
--production -  (8 , 13, 18,7,12,17 )  maintenance - (15, 16,  20, 21 )
    -- step1-This query for  Total  complettion-
	
select wo_occurances.actual_start,wo_occurances.actual_end,standard_execution_time from wo_occurances
inner join wo_main on wo_main.id = wo_occurances.wo_main_id
inner join wo_occurance_assignees as assignee on assignee.wo_occurance_id = wo_occurances.id
where wo_occurances.status in ('Done') and wo_occurances.start_at::date between 
 '2025-03-01' and '2025-03-31'  and wo_main.department_id::integer in (8 , 13, 18,7,12,17 )  -- ('7','8','12','13','17','18')


     -- step2--Completed WO :This query for How Many WO completion in Within Time duration---
SELECT  ---*
    wo_occurances.actual_start,
    wo_occurances.actual_end,
   	standard_execution_time
	
FROM 
    wo_occurances
INNER JOIN 
    wo_main 
    ON wo_main.id = wo_occurances.wo_main_id
INNER JOIN 
    wo_occurance_assignees AS assignee 
    ON assignee.wo_occurance_id = wo_occurances.id
WHERE 
    wo_occurances.status = 'Done'
    AND wo_occurances.start_at::date between  '2025-03-01' and '2025-03-31'  ---('7','8','12','13','17','18')
    and wo_main.department_id in (8 , 13, 18,7,12,17 ) 
    AND EXTRACT(EPOCH FROM 
	(wo_occurances.actual_end - wo_occurances.actual_start) / 60) < standard_execution_time ;



--total abnormalities (coulm data)  --follow
   -- 1.create abnormality ko accepted ke baad Assignee or department ko assign karna hota hai, Jis se current department colunn me id aati hai Yahi current_dept me aadhar par,
   --       CXO dashbaord me abnormility Dilhai deti Hai
   -- 2. abnormalities CXO dashbord Me abnormalities dikhai deti hai jinka Me current_department NULL Nahi Hota hai,
select  * --count(*) as count, issue_statuses.name 
from issues 
inner join issue_statuses on issue_statuses.id = issues.issue_status_id
inner join issue_raise_request_types on issue_raise_request_types.id = issues.raise_request_type_id
where issues.time_of_reporting_of_issue::date between  '2025-03-01' and '2025-03-31'
and issues.current_department::integer in  (15, 16,20, 21 )   --- (8 , 13, 18,7,12,17 ) ---and issue_status_id != 11
group by issue_statuses.name

select * from issue_raise_request_types order by id
-- "id"	"name"
-- 1	"From-Scheduled-Activities"
-- 2	"Others"
select * from issue_statuses order by id
-- "id"	"name"
-- 11	"Done"
-- 12	"Done-For-Review"

--total overdues
select issue_statuses.name as status, count(*) as count 
from issues 
inner join issue_statuses on issue_statuses.id = issues.issue_status_id
inner join issue_raise_request_types on issue_raise_request_types.id = issues.raise_request_type_id
where issues.time_of_reporting_of_issue::date between  '2025-03-01' and '2025-03-31'
and issues.current_department::integer in    (8 , 13, 18,7,12,17 ) 
and issues.issue_status_id in (3,5,8,6,9)  
group by issue_statuses.name

select * from issue_statuses where id in (3,5,8,6,9)  order by id
-- "id"	"name"
"id"	"name"
3	"Open"
5	"Assigned"
6	"Accepted"
8	"In-Progress"
9	"Paused"