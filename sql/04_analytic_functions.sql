--ANALYTIC FUNKSIYALAR:
--RANK -hesablarin umumi dovriyyesine gore siralanmasi:
select a.account_id,
       a.account_code,
       a.account_type,
       a.account_name,
       sum(l.debit_amount) as total_debit,
       sum(l.credit_amount) as total_credit,
       sum(l.debit_amount + l.credit_amount) as total_turnover,
       rank() over (order by sum(l.debit_amount + l.credit_amount) desc) as turnover_rank
  from gl_accounts a
  join gl_je_lines l
    on a.account_id = l.account_id
  join gl_je_headers h
    on l.je_header_id = h.je_header_id
 where h.status = 'POSTED'
 group by a.account_id, a.account_code, a.account_type, a.account_name;



--DENSE RANK- hesablarin debit dovriyyesine gore siralanmasi
select a.account_id,
       a.account_code,
       a.account_type,
       a.account_name,
       sum(l.debit_amount) as total_debit,
       dense_rank() over (order by sum(l.debit_amount) desc) as debit_rank
  from gl_accounts a
  join gl_je_lines l
    on a.account_id = l.account_id
  join gl_je_headers h
    on l.je_header_id = h.je_header_id
 where h.status = 'POSTED'
 group by a.account_id, a.account_code, a.account_type, a.account_name;



--ROW NUMBER- her hesab uzre son posted edilmis 3 emeliyyati cixarmaq
select *
  from (select a.account_code,
               a.account_name,
               h.je_header_id,
               h.journal_date,
               h.posted_date,
               l.debit_amount,
               l.credit_amount,
               l.description,
               row_number() over (partition by a.account_id order by h.posted_date desc) as rn
          from gl_accounts a
          join gl_je_lines l
            on a.account_id = l.account_id
          join gl_je_headers h
            on l.je_header_id = h.je_header_id
         where h.status = 'POSTED')
 where rn <= 3;


--SUM OVER- her hesab uzre running balance
select a.account_code,
       a.account_name,
       h.je_header_id,
       h.posted_date,
       l.debit_amount,
       l.credit_amount,
       l.debit_amount - l.credit_amount as net_balance,
       sum(l.debit_amount - l.credit_amount) over (partition by a.account_id order by h.posted_date rows between unbounded preceding and current row) as running_balance
  from gl_accounts a
  join gl_je_lines l
    on a.account_id = l.account_id
  join gl_je_headers h
    on l.je_header_id = h.je_header_id
 where h.status = 'POSTED';

--Ayliq maliyye dovriyessinin muqayisesi
select month_name,
       total_debit,
       previous_month_debit,
       total_debit - previous_month_debit as debit_change
  from (select month_name,
               total_debit,
               lag(total_debit) over (order by month_date) as previous_month_debit
          from (select trunc(h.posted_date, 'MM') as month_date,
                       to_char(h.posted_date, 'YYYY-MM') as month_name,
                       sum(l.debit_amount) as total_debit
                  from gl_je_headers h
                  join gl_je_lines l
                    on h.je_header_id = l.je_header_id
                 where h.status = 'POSTED'
                 group by trunc(h.posted_date, 'MM'),
                          to_char(h.posted_date, 'YYYY-MM')));


