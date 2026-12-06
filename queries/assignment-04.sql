-- task-01 
select 
c.Code ,
c.Title as Course,
d.Name as Department,
c.CreditHours,
c.Price
from academic.Courses as c
inner join academic.Departments as d on d.Id = c.DepartmentId
where c.IsActive = 1
order by c.Code asc ;


-- task-02
select 
D.Code,
D.Name AS Department,
C.Code AS CourseCode ,
 isNull(C.Title  ,'No Courses Available') AS Courses
	from academic.Departments as D
	left join academic.Courses AS C on D.Id = C.DepartmentId
order by Department asc,
		 Courses asc ;

-- task-03
select
st.StudentNumber as StudentNo ,
u.FirstName + ' '+ u.LastName as fullName ,
u.Email ,
isNull(u.PhoneNumber ,'not provided') as phone ,
st.AdmissionDate as admitted ,
DATEDIFF(DAY ,st.AdmissionDate,GETUTCDATE()) as  DaysSinceAdmission,
st.CurrentGpa as GPA
	from [identity].StudentProfiles AS st
	inner join [identity].Users AS u on u.Id = st.UserId
	order by admitted desc,
			StudentNo asc  ;

-- task-04
select 
C.Code ,
C.Title AS Course ,
C.CreditHours,
C.Price 
	from academic.Courses As C
	left join content.CourseModules AS CM ON CM.CourseId = C.Id
	WHERE CM.Id is null and c.IsActive = 1 
	order by c.CreditHours desc ,
			 Course asc ;


-- task-05 
select 
st.StudentNumber ,
invoices.InvoiceNumber as invoice,
invoices.TotalAmount as total,
invoices.PaidAmount as paid ,
(invoices.TotalAmount - invoices.PaidAmount) as Remaining ,
invoices.DueAtUtc,
DATEDIFF(DAY,GETUTCDATE(),invoices.DueAtUtc) as DaysUntilDue
		from finance.Invoices as invoices
		inner join [identity].StudentProfiles as st on invoices.StudentId = st.Id
		where invoices.PaidAmount < invoices.TotalAmount
		order by Remaining desc ,
				invoice asc ;

-- task-06
select
	i.InvoiceNumber as invoices ,
	i.TotalAmount as invoiceTotal ,
	case
		when p.Amount is null then 0 
		else p.Amount
	end as payment ,
	p.PaidAtUtc ,
	case 
		when p.PaidAtUtc is null and p.Amount is null then 'No Qualifying Payment'
		else 'Payment Recorded'
	end as status
from finance.Invoices as i
left join finance.Payments as p on p.InvoiceId = i.Id and p.Amount >= 500 
order by invoices asc,
		 p.PaidAtUtc desc ;


-- task-07
select
	c.Title as course ,
	concat(c.Code, '-', s.SectionCode) as secion,
	t.StartDate ,
	t.EndDate,
	t.Name as term ,
	s.Capacity as seat  ,
	DateDiff(day,t.StartDate ,t.EndDate) AS termLength
	from delivery.Sections as s
	inner join academic.Courses as c on c.Id = s.CourseId
	inner join delivery.AcademicTerms as t on s.TermId = t.Id
	where c.IsActive = 1
	order by t.StartDate desc ,
			secion asc ;
-- task-08
select
	st.StudentNumber as stundentNO ,
    u.FirstName + ' ' + u.LastName as fullname ,
	s.SectionCode as section ,
	e.EnrolledAtUtc ,
	e.FinalScore ,
	Case 
		when e.FinalScore is null then 'Pending'
		else e.FinalGrade
	End as Grade
	from delivery.Enrollments as e
	inner join [identity].StudentProfiles as st  on e.StudentId = st.Id 
	inner join delivery.Sections as s  on e.SectionId = s.Id
    inner join [identity].Users as u on st.UserId = u.Id
	order by e.FinalScore desc , st.StudentNumber asc ;

-- task-09 
select 
		c.Title as course,
		cm.Title as module ,
		l.Title as lesson ,
			case
				when cm.Id is null then ' Module missing'
				when l.Id is null then 'lesson missing'
				when l.IsPublished = 0 then 'Draft'
				else 'Ready'
			END AS status ,
		isNull(l.EstimatedMinutes , 0) as minutes 
	from academic.Courses as c
	 left join content.CourseModules as cm on c.Id = cm.CourseId
	 left join content.Lessons as l on cm.Id = l.ModuleId
	order by course asc , cm.SortOrder asc ,l.SortOrder asc ;

-- task-10
select 
	i.EmployeeNumber ,
	CONCAT(u.FirstName , ' ' , u.LastName ) as Instructor ,
	i.AcademicTitle as Title ,
	c.Title as course ,
	s.SectionCode as section,
	DATEDIFF( MONTH,i.HireDate,GETUTCDATE()) -
		CASE
			 WHEN DAY(GETUTCDATE()) < DAY(i.HireDate) THEN 1
			 ELSE 0
		END as monthsOfService
from [identity].InstructorProfiles as i
inner join [identity].Users as u on i.UserId = u.Id 
inner join delivery.SectionInstructors as se on i.Id = se.InstructorId
inner join delivery.Sections as s on se.SectionId = s.Id
inner join academic.Courses as c on s.CourseId = c.Id
order by i.HireDate asc , Instructor asc ;


-- task-11
select 
	st.StudentNumber as StudentNo,
	CONCAT(u.FirstName , ' ' , u.LastName) as Name ,
	c.Code as Code ,
	c.Title as course ,
	s.SectionCode as section ,
	c.PassingScore as passScore,
	e.FinalScore as score ,
	 e.FinalScore - c.PassingScore  as Difference ,
	case
		when e.FinalScore >= c.PassingScore then ' passed'
		when e.FinalScore is null then 'pending'
		else 'failed'
	end as Result
		
from delivery.Enrollments as e
inner join [identity].StudentProfiles as st on e.StudentId = st.Id
inner join delivery.Sections as s on e.SectionId = s.Id
inner join academic.Courses as c on c.Id = s.CourseId
inner join [identity].Users as u on st.UserId = u.Id
order by course asc , score desc ;


-- task-12
select
c.Title as course,
s.SectionCode as section,
s.Capacity as Capacity,
COUNT(CASE 
			WHEN es.CountsTowardCapacity = 1 then e.Id 
		END)  As seatTaken ,
 s.Capacity - COUNT(Case
		when es.CountsTowardCapacity = 1 then e.Id 
		END ) AS SeatLeft ,
	CASE
    WHEN s.Capacity = 0 THEN NULL
    ELSE
        COUNT(CASE
            WHEN es.CountsTowardCapacity = 1 THEN e.Id
        END) * 100.0 / s.Capacity
END AS OccupancyPercentage
from academic.Courses as c
inner join delivery.Sections as s on c.Id = s.CourseId
inner join delivery.Enrollments as e on s.Id = e.SectionId
inner join ref.EnrollmentStatuses as es on e.EnrollmentStatusId = es.Id
where c.IsActive = 1
GROUP BY
    s.Id,
    c.Title,
    s.SectionCode,
    s.Capacity
HAVING COUNT(
    CASE
        WHEN es.CountsTowardCapacity = 1 THEN e.Id
    END
) >= 20
order by OccupancyPercentage desc ,section asc;


-- task-13 
select 
c.Code as Code ,
c.Title as Course ,
MAX(e.FinalScore) as Highest,
MIN(e.FinalScore) as Lowest ,
AVG(e.FinalScore) as Average,
Count(case
			when e.FinalScore >= c.PassingScore then e.Id
		End ) as Passed ,
Count( case 
		   when e.FinalScore < c.PassingScore then e.Id
		   End ) as fail 
from delivery.Enrollments as e
inner join delivery.Sections as s on e.SectionId = s.Id 
inner join academic.Courses as c on s.CourseId = c.Id 
where c.IsActive = 1 
group by c.Id , c.Code ,c.Title
HAVING
    COUNT(e.FinalScore) >= 10
    AND AVG(e.FinalScore) >= 85
ORDER BY Average DESC, Code ASC;


-- task-14
select
year(e.EnrolledAtUtc) as Year,
month(e.EnrolledAtUtc) as Month,
Count(e.Id) AS Enrollment,
COUNT( distinct e.StudentId ) as student ,
Count( distinct s.CourseId) as courses
from delivery.Enrollments as e 
inner join delivery.Sections as s on e.SectionId = s.Id 
inner join academic.Courses as c on s.CourseId = c.Id 
where YEAR(e.EnrolledAtUtc) = YEAR(GETUTCDATE())
GROUP BY
    YEAR(e.EnrolledAtUtc),
    MONTH(e.EnrolledAtUtc)
Having 
COUNT(e.Id) >=20 
ORDER BY Year ASC, Month ASC;


-- task-16
SELECT *
FROM academic.Courses
WHERE IsActive = 1
AND CreditHours IN
(
    SELECT DISTINCT TOP 2 CreditHours
    FROM academic.Courses
    WHERE IsActive = 1
    ORDER BY CreditHours DESC
);


-- task-17
SELECT
    c.Code,
    c.Title AS Course,
    c.CreditHours,
    c.Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
AND c.Price =
(
    SELECT MAX(c2.Price)
    FROM academic.Courses AS c2
    WHERE c2.IsActive = 1
      AND c2.Price <
      (
          SELECT MAX(c3.Price)
          FROM academic.Courses AS c3
          WHERE c3.IsActive = 1
      )
)
ORDER BY c.CreditHours DESC, c.Title ASC, c.Code ASC;


-- task-18
SELECT
    d.Name AS Department,
    c.Code,
    c.Title AS Course,
    c.Price 
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON c.DepartmentId = d.Id
WHERE c.IsActive = 1
  AND c.Price =
  (
      SELECT MAX(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.DepartmentId = c.DepartmentId
        AND c2.IsActive = 1
  )
ORDER BY d.Name ASC, c.Title ASC, c.Code ASC;


-- task-19
SELECT
    d.Name AS Department,
    COUNT(ca.CourseAverage) AS GradedCourses,
    AVG(ca.CourseAverage) AS DepartmentAverage
FROM academic.Departments AS d
INNER JOIN
(
    SELECT
        c.DepartmentId,
        c.Id AS CourseId,
        AVG(e.FinalScore) AS CourseAverage
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s
        ON c.Id = s.CourseId
    INNER JOIN delivery.Enrollments AS e
        ON s.Id = e.SectionId
    GROUP BY c.DepartmentId, c.Id
) AS ca
    ON d.Id = ca.DepartmentId
GROUP BY d.Id, d.Name
ORDER BY DepartmentAverage DESC, Department ASC;
