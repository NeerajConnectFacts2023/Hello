
select * from mdl_objects where object_type_id = 9 order by id

---======================FURNACE============================-----------------
-- '2025-07-08'  
---------- Total Production /Gross Production -------------
select sum(actual_qty) as actual_qty from mdl_oee_performance_actuals as performance
where performance.line_parent_id = 5 and 
performance.production_date between   '2025-07-08' and '2025-07-08'

--or
-- select  *  --sum(total_actual_quantity) as actual_qty
-- from tmt_furnace_production_txn  
-- where section_id = 5 and production_date between '2025-07-08' and '2025-07-08'
-- -- and status in('completed')    
-- order by id desc limit 200
 

-- Total run time
Select sum(actual_heat_cycle_time) /60 ,sum(actual_heat_cycle_time)/3600    
from public.tmt_furnace_production_txn 
where production_date= '2025-07-08'    ---and status in('completed')    and
line_id in(3161,3162,3163,3164)



----------------------PTU------Heat Lelevel par
-- download furnace 

-- SELECT Sum ( COALESCE(it_furnace_power_consumption,0) + COALESCE(it_furnace_power_consumption,0)  )
-- FROM tmt_power_consumption_production_day
-- -- SELECT  sum (it_furnace_power_consumption) +  sum(it_furnace_power_consumption)  
-- -- FROM public.tmt_power_consumption_production_day 
-- where  production_date  between '2025-07-07' and '2025-07-07' --order by id desc

-- select * FROM public.tmt_power_consumption_production_day  where  production_date  between '2025-04-01' and '2025-04-30' limit 10

---Average Cycle Time -- Total runtime / no of heats


---==========Heats widget===============================

 -- For heats-------- Average quantity produced MT/heats (Heats widget)-------------
select count(*) as Heats , avg(total_actual_quantity) as avg_quantity, 
sum(actual_heat_cycle_time) / 60 as total_duration_in_mins
from public.tmt_furnace_production_txn
where production_date between '2025-07-08' and '2025-07-08'   and status in('completed')        

---Regular heats-----Count of heats ,avg duration,count of heats above avg heat duration (Heats widget)-------------
                      -- for is_sintering_heat --it's   'yes'
  
SELECT 
    COUNT(*) AS Heats,
    AVG(actual_heat_cycle_time) / 60 AS total_duration_in_mins,
    COUNT(CASE 
		  WHEN actual_heat_cycle_time > 
	      (SELECT AVG(actual_heat_cycle_time) 
	FROM public.tmt_furnace_production_txn 
	WHERE production_date between '2025-07-08' and '2025-07-08'   ) 
	THEN 1 END) AS heats_above_avg
FROM 
    public.tmt_furnace_production_txn
WHERE 
    production_date between '2025-07-08' and '2025-07-08'  
  and status in('completed')   	--and is_sintering_heat = 'yes' 

-- Mangnese Consumption  :
select * from mdl_materials where name = 'Manganese' --id =61

select sum(actual_quantity) as Kg   --,  sum(total_actual_quantity) as MT ,  sum(actual_quantity) / sum(total_actual_quantity)
from tmt_furnace_production_inputs_txn 
inner join tmt_furnace_production_txn on 
tmt_furnace_production_txn.id = tmt_furnace_production_inputs_txn.tmt_furnace_production_id
where tmt_furnace_production_txn.section_id = 5 and 
tmt_furnace_production_inputs_txn.material_id = 61 and 
tmt_furnace_production_inputs_txn.production_date between  '2025-07-07' and '2025-07-07'  




--===Average Yield  =  = 100 - Average Burning Loss 
-- NOTE : Sum of  Average Yield + Average Burning Loss = 100
-- We are not calculate   Average Yield KPI , we get it  Average Yield  = 100 - Average Burning Loss 

--====Average Burning Loss-----------------------------------------
-- Average Burning Loss  = Sum of qty_of_ScrapConsumedMT / Sum of Burning_Loss_after_addition_of_Charge_Qty

WITH  Burning_Loss_Data as (
      select mdl_materials.name,sum(actual_quantity) actual_quantity,
      (sum(actual_quantity) / 100) * burning_loss_in_percentage + sum(actual_quantity) as qty_of_ScrapConsumedMT,
      (((sum(actual_quantity) / 100) * burning_loss_in_percentage + sum(actual_quantity)) * burning_loss_in_percentage)/100 Burning_Loss_after_addition_of_Charge_Qty
from tmt_furnace_production_inputs_txn 
inner join mdl_materials on mdl_materials.id =  tmt_furnace_production_inputs_txn.material_id
inner join tmt_furnace_production_txn as ftxn on ftxn.id = tmt_furnace_production_inputs_txn.tmt_furnace_production_id
where ftxn.production_date between  '2025-07-08' and '2025-07-08'    AND ftxn.end_at is not null  
and tmt_furnace_production_inputs_txn.type like '%charge_mix%'
and status in('completed')
group by burning_loss_in_percentage, mdl_materials.name   )

Select Sum(Burning_Loss_after_addition_of_Charge_Qty)  /  Sum(qty_of_ScrapConsumedMT)  * 100
from  Burning_Loss_Data

---------------------Top three Downtimes widget-----------------

select name, count(distinct(group_id)) as total_occurances_times, description,sum(downtime_in_sec) / 60 As downtime_in_mint
from mdl_oee_availability_actuals as downtime
inner join mdl_downtime_codes on downtime.downtime_code_id = mdl_downtime_codes.id
where production_date between  '2025-04-01'  and '2025-04-30'  
and line_parent_id in (5)  
group by name, description
order by sum(downtime_in_sec) desc  limit 5





-- CXO Caster 
---------- Total Production /Gross Production -------------
select sum(actual_qty) as actual_qty from mdl_oee_performance_actuals as performance
where performance.line_parent_id = 5 and 
performance.production_date between '2025-04-01' and '2025-04-30' 

----------------------PTU------
SELECT sum (caster_power_consumption_value) 
FROM tmt_power_consumption_production_day 

where  production_date  between '2025-04-01' and '2025-04-30' --order by id desc


-------- Total losses (Molten)-------------
select reason,sum(quantity_rejected)  , sum(quantity_rejected)/1000 as losses_MT
from mdl_oee_quality_actuals as quality
inner join mdl_material_quality_reasons as reasons on quality.reject_downtime_code_id = reasons.id
where production_date  between '2025-04-01' and '2025-04-30'  
and reason in ('Tundish Loss' , 'Launder Loss', 'End Front Cut' , 'Laddle Outer Loss' , 'Power Cut Loss') group by reason

-------- Total loss KPI-------------
select reason,sum(quantity_rejected)  , sum(quantity_rejected)/1000 as losses_MT
from mdl_oee_quality_actuals as quality
inner join mdl_material_quality_reasons as reasons on quality.reject_downtime_code_id = reasons.id
where production_date  between '2025-04-01' and '2025-04-30'  
and reason in ('Tundish Loss' , 'Launder Loss', 'End Front Cut' , 'Laddle Outer Loss' , 'Power Cut Loss') group by reason

----- Total losses widget Contribution Percentage = losses/ Total Prodution*100
        ---Using same query

---
-------- Sequence Breaks-------------
SELECT count(*), count(*)/30 FROM public.tmt_material_life_tracking_txn 
where production_date  between  '2025-04-01' and '2025-04-30'  
and actual_life_count = 0 and object_id = 8053   


-------- Billets Bypassed -------------
select sum(action_count),sum(action_count)/30  from public.mdl_oee_quality_details_actuals
where production_date between '2025-04-01' and '2025-04-30'  
and action_type not like '%Accept%' and section_id = 6

-------- Avg  Ladle temperature losses -------------
select avg(ladle_temperature) 
from public.tmt_caster_production_txn
where production_date between  '2025-04-01' and '2025-04-30'  

-------- Sequence Breaks-------------
SELECT *
FROM public.tmt_material_life_tracking_txn 
where production_date  between  '2025-04-01' and '2025-04-30'  
and actual_life_count = 0 and object_id = 8053  

SELECT * FROM public.mdl_oee_scheduled_stops_actual_occurance where  production_date between '2025-04-01' and '2025-04-30'   
ORDER BY id DESC LIMIT 100

-------- Top 5 Sequence Breaks for caster-------------
select count(distinct(group_id)) as total_occurances_times, codes.name as code_name ,description, sum(duration_in_sec) / 60 as duration_in_min
from mdl_oee_scheduled_stops_actual_occurance as schedule
inner join mdl_downtime_codes as codes on codes.id = schedule.downtime_code_id
inner join mdl_downtime_object_maps as downtime_object_maps on 
downtime_object_maps.downtime_code_id = codes.id
where downtime_object_maps.entity_type = 9 and 
downtime_object_maps.entity_id in (8053) and 
downtime_object_maps.is_active = true and
codes.is_active = true and 
codes.downtime_category_id = 93
and production_date between '2025-04-01' and '2025-04-30'  
group by codes.name,description
order by duration_in_min desc

SELECT * FROM public.mdl_downtime_categories where  id = 93  --  Sequence Break / सीक्वन्स ब्रेक 

------============RM KPIS============--

-- Gross Production
---------- Total Production /Gross Production -------------
select sum(actual_qty) as actual_qty from mdl_oee_performance_actuals as performance
where performance.line_parent_id = 7 and 
performance.production_date between '2025-04-01' and '2025-04-30' 

----Per day production (MT/day)-----
select sum(actual_qty)/30 as actual_qty from mdl_oee_performance_actuals as performance
where performance.line_parent_id = 7 and 
performance.production_date between '2025-04-01' and '2025-04-30'   --30 number of days

----------------------PTU-------------------------------------------------------
SELECT sum (rolling_mill_power_consumption_value) 
FROM tmt_power_consumption_production_day 
where  production_date  between '2025-04-01' and '2025-04-30' --order by id desc


-------- Size Wise Production (Rolling Mill)-------------
select rolling_mill.tmt_sku as tmt_sku, name as tmt_name,count(name),
sum(heat_run_time) as total_run_time_sec, sum(heat_run_time)/60 as total_run_time_mint ,sum(actual_qty) as total_production,
sum(actual_qty) / 30  as total_production_per_day
from tmt_rolling_mill_heat_production_txn as rolling_mill inner join
mdl_materials material ON material.id = cast(rolling_mill.tmt_sku as int)
inner join mdl_oee_performance_details_actuals performance on performance.run_id = rolling_mill.run_id
where rolling_mill.production_date BETWEEN  '2025-04-01' and '2025-04-30'  
and rolling_mill.heat_end is not null group by rolling_mill.tmt_sku, name
order by sum(actual_qty) desc limit 20

---------------------Top three Downtimes widget-----------------

select  name,count(distinct(group_id)) as total_occurances_times,sum(downtime_in_sec) as downtime_in_sec,sum(downtime_in_sec / 60) As downtime_in_mint
from mdl_oee_availability_actuals as downtime
inner join mdl_downtime_codes  on downtime.downtime_code_id = mdl_downtime_codes.id
where production_date between   '2025-04-01'  and '2025-04-30' 
and  downtime.line_parent_id in (7)  
group by  mdl_downtime_codes.name, mdl_downtime_codes.id
order by sum(downtime_in_sec) desc  limit  3