--VIEW-LAR
 --AP fakturalar uzre qalmis borclari gosteren view:
 create or replace view vw_ap_debt as
 select ap_invoice_id, 
 supplier_id,
 ap_invoice_date,
 ap_due_date,
 ap_invoice_amount, 
 ap_paid_amount,
 ap_invoice_amount-ap_paid_amount as remaining_amount,
 case when ap_due_date<trunc(sysdate) then 'overdue'
   else 'not overdue'
     end as debt_status
 from ap_invoices_all
 where ap_invoice_amount>ap_paid_amount;
 
 select * from vw_ap_debt;
--AR fakturalari uzre de borclari gosteren view yaradaq:
create or replace view vw_ar_debt as
select ar_invoice_id, 
customer_id,
ar_invoice_date, 
ar_due_date, 
ar_invoice_amount,
 ar_received_amount,
ar_invoice_amount-ar_received_amount as remaining_amount,
case when ar_due_date<trunc(sysdate) then 'overdue'
  else 'not overdue'
    end as debt_status
    from ar_invoices_all
    where ar_invoice_amount>ar_received_amount;
  
  select * from vw_ar_debt;  
    
 --Journal Entry Vieew
 create or replace view vw_je_entry as
 select h.je_header_id,
  h.journal_date,
   h.description,
 l.account_id, 
 l.debit_amount,
  l.credit_amount
 from gl_je_headers h
 join gl_je_lines l
 on h.je_header_id=l.je_header_id
 where h.status='POSTED';

select * from vw_je_entry;

--her muhasinbat hesabi uzre umumi debit ve kredit meblegini saxlayan materialized view yaradaq:
create materialized view mv_summary
refresh complete on demand
as
select a.account_id, 
a.account_code, 
a.account_name,
 a.account_type, 
 a.normal_balance,
sum(l.debit_amount) total_debit,
sum(l.credit_amount) total_credit,
case when a.normal_balance='DEBIT' 
  then sum(l.debit_amount-l.credit_amount)
    else sum(l.credit_amount-l.debit_amount)
      end as account_balance
from gl_accounts a
join gl_je_lines l
on a.account_id=l.account_id
join gl_je_headers h
on h.je_header_id=l.je_header_id
where h.status='POSTED'
GROUP BY a.account_id, 
a.account_code, 
a.account_name, 
a.account_type, 
a.normal_balance;

select * from mv_summary;

begin
  dbms_mview.refresh('mv_summary','C');
  end;
