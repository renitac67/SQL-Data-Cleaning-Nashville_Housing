Create table Nashville_Housing (
    UniqueId INT,
    ParcelID VARCHAR(50),
    LandUse VARCHAR(100),
    PropertyAddress TEXT,
    SaleDate VARCHAR(50),
    SalePrice NUMERIC,
    LegalReference VARCHAR(100),
    SoldAsVacant VARCHAR(10),
    OwnerName TEXT,
    OwnerAddress TEXT,
    Acreage DECIMAL(10,2),
    TaxDistrict VARCHAR(100),
    LandValue NUMERIC,
    BuildingValue NUMERIC,
    TotalValue NUMERIC,
    YearBuilt INT,
    Bedrooms INT,
    FullBath INT,
    HalfBath INT
);
SELECT * FROM Nashville_Housing 
---- Standardize Date Format
select to_date(saledate, 'YYYY-MM-DD') AS converted_date
from Nashville_Housing 
---set the corrected date
Update Nashville_Housing
SET saledate = to_date(saledate, 'YYYT-MM-DD') 
--Create New Column (for saledateconverted)
alter table Nashville_Housing 
Add saledateconverted Date;
--Update New Column as saledateconverted
Update Nashville_Housing
SET saledateconverted = to_date(saledate, 'YYYT-MM-DD') 
-- Drop the old column (i.e, saledate)
ALTER TABLE Nashville_Housing
DROP COLUMN saledate;
--Check NULLs in important columns
select 
count (*) as total_rows,
count (*) - Count(parcelid) as parcelid_nulls,
count (*) - Count(propertyaddress) as propertyaddress_nulls,
count (*) - Count(ownername) as ownername_nulls,
count (*) - Count(owneraddress) as owneraddress_nulls,
COUNT(*) - COUNT(taxdistrict) AS taxdistrict_nulls,
COUNT(*) - COUNT(saledateconverted) AS saledateconverted_nulls,
COUNT(*) - COUNT(saleprice) AS saleprice_nulls,
COUNT(*) - COUNT(legalreference) AS legalreference_nulls
FROM Nashville_Housing;

select parcelid,
propertyaddress,
COUNT (*) AS cnt
from Nashville_Housing
group by parcelid, propertyaddress
having count (*) > 1;
--It tells you that the ParcelID + PropertyAddress combination is repeated.
--However, it does not necessarily mean the row is a true duplicate.
select * from Nashville_Housing
where parcelid = '091 07 0 389.00';



--Checking real Duplicate Records (using ROW No)
WITH RowNumCTE AS (
SELECT *,
ROW_NUMBER ()OVER (PARTITION BY 
parcelid, propertyaddress
order by uniqueid ) as row_num
from Nashville_housing)
select * 
from RowNumCTE 
--verified the are duplicate records I need to delete them
with RowNumCTE AS (
SELECT *,
ROW_NUMBER ()OVER (PARTITION BY 
parcelid, propertyaddress
order by uniqueid ) AS row_num
from Nashville_housing)
delete from Nashville_housing
where uniqueid IN (
SELECT uniqueid 
FROM RowNumCTE
WHERE row_num >1 );
-- DELETE 5865

--Check duplicates are gone
SELECT ParcelID,
       PropertyAddress,
       COUNT(*)
FROM Nashville_Housing
GROUP BY ParcelID, PropertyAddress
HAVING COUNT(*) > 1;
--👉 This should return 0 rows
select  COUNT (*) from Nashville_Housing


select distinct parcelid
from Nashville_housing
where propertyaddress is Null
--THERE ARE NO MISSING PROPERTY ADDRESSES

--First confirm the NULLs properly
--propertyaddress >0  then self join needed 
--👉  we need Same ParcelID, one missing, one filled.


--You are fixing missing values in: PropertyAddress using other rows in the same table.
--ANd <> means do not match the rows do not match the row with itself 

UPDATE Nashville_Housing a
set a.propertyaddress = b.propertyaddress
from Nashville_Housing b
where a.ParcelID = b.ParcelID
and a.uniqueid <> b.uniqueid 
AND a.PropertyAddress IS NULL;
--
UPDATE a
SET PropertyAddress =
COALESCE(a.PropertyAddress,b.PropertyAddress)
FROM NashvilleHousing a
JOIN NashvilleHousing b
ON a.ParcelID = b.ParcelID
AND a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress IS NULL;
--What ISNULL does: If value1 is NOT NULL → use value1, If value1 IS NULL → use value2	

--Split Property Address into Address and City
select 
split_part(propertyaddress,',',1) as SplitPropertyaddress,
split_part(propertyaddress,',',2) as SplitPropertycity  
from Nashville_housing

--Create Columns  ()
alter table Nashville_Housing
add splitPropertyaddress VARCHAR(100);
-- Update the table 
Update Nashville_Housing 
set SplitPropertyaddress = split_part(propertyaddress,',',1)

--Create Columns  (for city)
alter table Nashville_Housing
add SplitPropertycity  VARCHAR(100);
-- Update the table 
UPDATE Nashville_Housing
SET splitpropertycity = split_part(propertyaddress, ',', 2);
select * from Nashville_Housing 
select * from Nashville_Housing

---- Split Owner Address
select
split_part(owneraddress,',',1) AS owner_address,
split_part(owneraddress,',',2) AS owner_city,
split_part(owneraddress,',',1) AS owner_state
from Nashville_Housing;
--Populate into new columns 
alter table Nashville_Housing
add column owner_address VARCHAR(100), 
add column owner_city VARCHAR(100), 
add column owner_state VARCHAR(50)
--set values
update Nashville_Housing
set 
owner_address = trim(split_part(owneraddress,',',1)),
owner_city = trim(split_part(owneraddress,',',2)),
owner_state = trim (split_part(owneraddress,',',3));

-- Standardize SoldAsVacant
select distinct soldasvacant,
  Case 
      when soldasvacant ='Y' Then 'Yes'
      when soldasvacant ='N' Then 'No'
      else soldasvacant 
   end 
select * From Nashville_Housing;	  
-- There are inconsistency Y, N,Yes,No 
Update Nashville_Housing
set soldasvacant = Case 
        when soldasvacant ='Y' Then 'Yes'
        when soldasvacant ='N' Then 'No'
        else soldasvacant
end ;
--Step 7: -- Remove Duplicates
with RowNumCTE AS (
SELECT *, 
ROW_NUMBER () over( partition by parcelid, propertyaddress,
                   saleprice,
                   saledateconverted,
                   legalreference
               ORDER BY uniqueid
			   ) as row_num
			   from Nashville_Housing
)select * from RowNumCTE
where row_num >1;

-- If u have duplicates then following query to use
WITH RowNumCTE AS (
    SELECT
        uniqueid,
        ROW_NUMBER() OVER (
            PARTITION BY
                parcelid,
                propertyaddress,
                saleprice,
                saledateconverted,
                legalreference
            ORDER BY uniqueid
        ) AS row_num
    FROM Nashville_Housing
)
DELETE FROM Nashville_Housing
WHERE uniqueid IN (
    SELECT uniqueid
    FROM RowNumCTE
    WHERE row_num > 1
);
--Drop the unused columns (Infor_schema means system table)
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'nashville_housing';
-- drop columns 
alter table Nashville_Housing
drop column owneraddress, 
drop column taxdistrict;

select * from Nashville_Housing
--text save 


