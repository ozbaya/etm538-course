-- ETM 538, Week 6 video: Orchestration, scheduling and retries; cost basics
--
-- samples.tpch is a benchmark data set included in every workspace. After running these,
-- open Query history and look at each query's duration and the data it read.

SELECT COUNT(*) AS line_items
FROM samples.tpch.lineitem;

SELECT l_returnflag, l_linestatus,
       SUM(l_quantity)      AS total_quantity,
       SUM(l_extendedprice) AS total_price,
       COUNT(*)             AS line_items
FROM samples.tpch.lineitem
GROUP BY l_returnflag, l_linestatus
ORDER BY l_returnflag, l_linestatus;
-- Result: four rows, one per combination of return flag and line status.
