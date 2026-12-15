--REPORTS
/*General Ledger (GL) header və line cədvəllərini JOIN edərək tam journal entry detallarını hazırlayan SQL sorğuları yazın.
 Hesabat aşağıdakı məlumatları əhatə etməlidir:
hesab üzrə debit və kredit bölgüsü,
maliyyə periodları üzrə məlumatlar.*/


--umumi hesabati cixaraq;
select a.account_code,
       a.account_name,
       h.je_header_id,
       h.journal_name,
       h.journal_category,
       
       l.je_line_id,
       l.line_number,
       l.description,
       l.debit_amount,
       l.credit_amount,
       
       h.je_header_id,
       h.journal_name,
       h.journal_category,
       h.journal_date,
       h.currency_code,
       to_char(h.journal_date, 'yyyy-mm') financial_period,
       h.status

  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id

  join gl_accounts a
    on l.account_id = a.account_id

 where h.status = 'POSTED';
 

--hesab uze debit ve kredit bolgusu
select a.account_id,
       a.account_code,
       a.account_name,
       a.account_type,
       sum(l.debit_amount) as total_debit,
       sum(l.credit_amount) as total_credit,
       sum(l.debit_amount) - sum(l.credit_amount) net_balance

  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id

  join gl_accounts a
    on l.account_id = a.account_id

 where h.status = 'POSTED'

 group by a.account_id, a.account_code, a.account_name, a.account_type;

--maliyye periodlari uzre hesabatlar
--burada journal_date uzre qruplasma ederek her ay uzre edilen maliyye emeliyyatlarini cixaraq
select to_char(h.journal_date, 'yyyy-mm') financial_period,
       sum(l.debit_amount) as total_debit,
       sum(l.credit_amount) as total_credit,
       sum(l.debit_amount) - sum(l.credit_amount) net_movement

  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id

  join gl_accounts a
    on l.account_id = a.account_id

 where h.status = 'POSTED'

 group by to_char(h.journal_date, 'yyyy-mm');

/*Trial Balance hesabatı yaradın:
ümumi debit,
ümumi kredit,
xalis balans
hesablamalarını account code və maliyyə periodlarına görə qruplaşdırın. 
Nəticələrin mühasibat dəqiqliyini və uyğunluğunu təmin edin.*/
select a.account_code,
       a.account_name,
       a.account_type,
       to_char(h.journal_date, 'yyyy') finacial_period,
       sum(l.debit_amount) as total_debit,
       sum(l.credit_amount) as total_credit,
       sum(l.debit_amount) - sum(l.credit_amount) net_balance
  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id

  join gl_accounts a
    on l.account_id = a.account_id

 where h.status = 'POSTED'

 group by to_char(h.journal_date, 'yyyy'),
          a.account_code,
          a.account_name,
          a.account_type
 order by account_code;


--muhasib duzgunluyu odur ki her maliyye periodunda total debit=toal credit olmalidir:
select to_char(h.journal_date, 'yyyy-mm') financial_period,
       sum(l.debit_amount) as total_debit,
       sum(l.credit_amount) as total_credit,
       sum(l.debit_amount) - sum(l.credit_amount) as difference,
       case
         when sum(l.debit_amount) - sum(l.credit_amount) = 0 then
          'Balanced'
         else
          'Unbalanced'
       end as accounting_status
  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id

  join gl_accounts a
    on l.account_id = a.account_id

 where h.status = 'POSTED'

 group by to_char(h.journal_date, 'yyyy-mm');

select h.je_header_id,
       h.journal_name,
       sum(l.debit_amount) as total_debit,
       sum(l.credit_amount) as total_credit,
       
       case
         when sum(l.debit_amount) = sum(l.credit_amount) then
          'balanced'
         else
          'not balaned'
       end as journal_status
  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id
 where h.status = 'POSTED'
 group by h.je_header_id, h.journal_name;
      
  
/*Journal Entry hesabatı hazırlayın. Hesabat aşağıdakı tranzaksiya səviyyəli məlumatları göstərməlidir:
jurnal ID-si,
posting date,
account code,
debit amount,
credit amount,
description sahələri (mövcuddursa)*/

select h.je_header_id as journal_id,
       h.journal_name,
       h.journal_category,
       h.posted_date,
       to_char(h.journal_date, 'YYYY-MM') as finance_period,
       h.status,
       a.account_code,
       a.account_name,
       l.line_number,
       l.debit_amount,
       l.credit_amount,
       l.description,
       
       case
         when l.debit_amount > 0 then
          'Debit'
         when l.credit_amount > 0 then
          'Credit'
       end as transaction_side

  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id

  join gl_accounts a
    on l.account_id = a.account_id

 where h.status = 'POSTED'

 order by h.posted_date, h.je_header_id;


/*Ledger Summary hesabatı yaradın:
hesab və period üzrə maliyyə hərəkətlərini aqreqasiya edin,
cumulative balance,
zaman üzrə bölgünü göstərin.*/

--Ledger summary umumi maliyye emeliyyatlarini gosterir
select a.account_code,
       count(*) transaction_count,
       sum(l.debit_amount) total_debit,
       sum(l.credit_amount) total_credit
  from gl_je_headers h
  join gl_je_lines l
    on h.je_header_id = l.je_header_id
  join gl_accounts a
    on l.account_id = a.account_id
 where h.status = 'POSTED'
 group by a.account_code;


--cumulative balance-ni gosterek:
select account_code,
       account_name,
       financial_period,
       total_debit,
       total_credit,
       net_movement,
       
       sum(net_movement) over (partition by account_code order by financial_period rows between unbounded preceding and current row) as cumulative_balance

  from (select a.account_code,
               a.account_name,
               
               to_char(h.journal_date, 'YYYY-MM') as financial_period,
               
               sum(nvl(l.debit_amount, 0)) as total_debit,
               
               sum(nvl(l.credit_amount, 0)) as total_credit,
               
               sum(nvl(l.debit_amount, 0)) - sum(nvl(l.credit_amount, 0)) as net_movement
        
          from gl_je_headers h
        
          join gl_je_lines l
            on h.je_header_id = l.je_header_id
        
          join gl_accounts a
            on l.account_id = a.account_id
        
         where h.status = 'POSTED'
        
         group by a.account_code,
                  a.account_name,
                  to_char(h.journal_date, 'YYYY-MM'))

 order by account_code, financial_period;

/*Hesabatları AP (Accounts Payable) və AR (Accounts Receivable) məlumatları ilə genişləndirin:
vendor invoice analizləri,
customer balance hesabatları,
outstanding payment-lər,*/

--Vendor invoice, yeni AP-techizatcilara odenilecek borclari gosterir 
--outstanding payable = invoice amount- paid amount

--techizatcilar uzre umumi borc analizini edek:
select s.supplier_id,
       s.supplier_name,
       sum(i.ap_invoice_amount) as total_invoice_amount,
       sum(i.ap_paid_amount) as total_paid_amount,
       sum(i.ap_invoice_amount - i.ap_paid_amount) as total_outstanding_amount
  from ap_suppliers s
  join ap_invoices_all i
    on s.supplier_id = i.supplier_id
 group by s.supplier_id, s.supplier_name;


--customer balance hesabatlari ise musteriler uzre analizlerdir, musterilerden alinacaq odenisler uzre hesabatlar bura daxildir
-- outstanding receivable = invoice amount - received amount
select * from ar_customers
select * from ar_invoices_all

select c.customer_id,
       c.customer_name,
       i.ar_invoice_code,
       i.ar_invoice_date,
       i.ar_due_date,
       i.ar_invoice_amount,
       i.ar_received_amount,
       i.ar_invoice_amount - i.ar_received_amount as outstanding_amount,
       i.payment_status
  from ar_customers c
  join ar_invoices_all i
    on c.customer_id = i.customer_id
 order by i.ar_due_date;

--her musterinin umumi ne qeder borcunun oldugunun hesabati:
select c.customer_id,
       c.customer_name,
       count(i.invoice_id) as total_invoices,
       sum(i.ar_invoice_amount) as total_invoice_amount,
       sum(i.ar_received_amount) as total_received_amount,
       sum(i.ar_invoice_amount - i.ar_received_amount) as total_outstanding_amount
  from ar_customers c
  join ar_invoices_all i
    on c.customer_id = i.customer_id
 group by c.customer_id, c.customer_name;

--her techizatci uzre borcumuzun miqdari
select s.supplier_id,
       s.supplier_code,
       s.supplier_name,
       sum(a.ap_invoice_amount) total_inv_amt,
       sum(a.ap_paid_amount) total_paid_amount,
       sum(a.ap_invoice_amount) - sum(a.ap_paid_amount) as total_ap_outstanding
  from ap_suppliers s
  join ap_invoices_all a
    on s.supplier_id = a.supplier_id
 group by s.supplier_id, s.supplier_code, s.supplier_name;

--indi umumi maliyye veziyyetini analiz edek:
select (select nvl(sum(ap_invoice_amount - ap_paid_amount), 0)
          from ap_invoices_all) as total_payable,
       (select nvl(sum(ar_invoice_amount - ar_received_amount), 0)
          from ar_invoices_all) as total_receivable,
       (select nvl(sum(ar_invoice_amount - ar_received_amount), 0)
          from ar_invoices_all) -
       (select nvl(sum(ap_invoice_amount - ap_paid_amount), 0)
          from ap_invoices_all) as net_income
  from dual;

ferq musbetdirse, demeli gozlenilen mebleg odenilecek meblegden coxdur, yeniki budce ucun musbet haldir.

--overdue invoices, yeni odenis muddeti kecmis ve tam odenilmemis fakturalari tapaq:
select ap_invoice_id,
       supplier_id,
       ap_due_date,
       ap_invoice_amount - ap_paid_amount as ap_remaining_debt,
       trunc(sysdate) - trunc(ap_due_date) as overdue_days
  from ap_invoices_all
 where ap_due_date < trunc(sysdate)
   and ap_paid_amount < ap_invoice_amount;
