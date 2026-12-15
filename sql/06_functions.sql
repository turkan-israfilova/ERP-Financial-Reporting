--FUNCTIONS     
--Indi oturulen hesabin mueyyen dovr araliginda net balance-ni hesablayan funksiya yaradaq:
create or replace function get_balance(p_account_id number,
                                       p_start_date date,
                                       p_end_date   date) return number is
  v_total_debit    number;
  v_total_credit   number;
  v_normal_balance varchar2(20);
  v_balance        number;
begin
  select normal_balance
    into v_normal_balance
    from gl_accounts
   where account_id = p_account_id;

  select nvl(sum(l.debit_amount), 0), nvl(sum(l.credit_amount), 0)
    into v_total_debit, v_total_credit
    from gl_je_lines l
    join gl_je_headers h
      on l.je_header_id = h.je_header_id
   where l.account_id = p_account_id
     and h.status = 'POSTED'
     and h.journal_date between p_start_date and p_end_date;

  if v_normal_balance = 'DEBIT' then
    v_balance := v_total_debit - v_total_credit;
  else
    v_balance := v_total_credit - v_total_debit;
  end if;

  return v_balance;
exception
  when no_data_found then
    raise_application_error(-20017, 'This Account ID doesnt exist');
end;
/  
  
 --konkret her hansisa supplier-e ne qeder borcumuzun oldugunu hesablayan funkiya yaradaq:
 create or replace function get_supplier_outstanding(p_supplier_id number)
   return number is
   v_outstanding number;
   v_supplier_id number;
 begin
   select supplier_id
     into v_supplier_id
     from ap_suppliers
    where supplier_id = p_supplier_id;
 
   select nvl(sum(ap_invoice_amount - ap_paid_amount), 0)
     into v_outstanding
     from ap_invoices_all
    where supplier_id = p_supplier_id;
 
   return v_outstanding;
 exception
   when no_data_found then
     raise_application_error(-20020, 'This supplier id not found');
 end;
     /
  select get_supplier_outstanding(p_supplier_id => 1) from dual;
 
 --konkret faktura uzre alinacaq meblegi hesablayan funksiya:
 create or replace function get_ar_outstanding(p_ar_invoice_id number)
   return number is
   v_outstanding number;
 begin
   select ar_invoice_amount - ar_received_amount
     into v_outstanding
     from ar_invoices_all
    where ar_invoice_id = p_ar_invoice_id;
 
   return v_outstanding;
 
 exception
   when no_data_found then
     raise_application_error(-20007, 'This AR invoice id not found');
 end;
 /    
 --konrekt musteriden alinacaq meblegi hesablyana funksiya yaradaq:
 create or replace function get_customer_outstanding(p_customer_id number)
   return number is
   v_customer_id       number;
   v_total_outstanding number;
 begin
   select customer_id
     into v_customer_id
     from ar_customers
    where customer_id = p_customer_id;
 
   select nvl(sum(ar_invoice_amount - ar_received_amount), 0)
     into v_total_outstanding
     from ar_invoices_all
    where customer_id = p_customer_id;
 
   return v_total_outstanding;
 
 exception
   when no_data_found then
     raise_application_error(-20022, 'This customer does not exist');
 end;
 
 select get_customer_outstanding(p_customer_id => 1) from dual;
 
 --Jurnal uzre Debit-Credit ferqini hesablayan funksiya yaradaq:
 create or replace function get_jl_difference(p_je_header_id number)
   return number is
   v_difference number;
 begin
   select nvl(sum(debit_amount), 0) - nvl(sum(credit_amount), 0)
     into v_difference
     from gl_je_lines
    where je_header_id = p_je_header_id;
 
   return v_difference;
 end;
/   
/*Biz gl_je_lines cedvelinde qesden balansli olmayan setirler yaratmisiq,
ele funksiya yaradaq ki, line balanslidirsa, balanced; balansli deyilse unbalanced neticesi cixarsin ve buna
esasen biz bilek ki, hesab balanslidir ya yox*/
create or replace function check_journal_balance(p_je_header_id number)
  return varchar2 is
  v_total_debit  number;
  v_total_credit number;
  v_line_count   number;
begin
  select count(*), sum(debit_amount), sum(credit_amount)
    into v_line_count, v_total_debit, v_total_credit
    from gl_je_lines
   where je_header_id = p_je_header_id;

  if v_line_count = 0 then
    return 'no lines';
  
  elsif v_total_debit = v_total_credit then
    return 'balanced';
  
  else
    return 'unbalanced';
  end if;
end;
/
select check_journal_balance(5) from dual;

 
/*bir dene funksiya yaradaq, hansi ki bu funksiya bize hansi hesablarda balans uygunsuzlugu var onlari cixarsin ki,
biz hemin sehvleri rahat tapib duzelis ede bilek:*/
create or replace function get_unbalanced_journals return sys_refcursor is
  v_cur sys_refcursor;
begin
  open v_cur for
    select h.je_header_id,
           h.journal_name,
           h.status,
           sum(l.debit_amount) as total_debit,
           sum(l.credit_amount) as total_credit,
           sum(l.debit_amount) - sum(l.credit_amount) as total_difference
      from gl_je_headers h
      join gl_je_lines l
        on h.je_header_id = l.je_header_id
     group by h.je_header_id, h.journal_name, h.status
    having sum(l.debit_amount) <> sum(l.credit_amount);

  return v_cur;
end;
/   
   declare
     v_cur        sys_refcursor;
     v_header_id  number;
     v_j_name     varchar2(100);
     v_status     varchar2(20);
     v_debit      number;
     v_credit     number;
     v_difference number;
   begin
     v_cur := get_unbalanced_journals;
   
     loop
       fetch v_cur
         into v_header_id,
              v_j_name,
              v_status,
              v_debit,
              v_credit,
              v_difference;
       exit when v_cur%notfound;
       dbms_output.put_line('Header ID: ' || v_header_id ||
                            ' Journal name: ' || v_j_name || ' Status: ' ||
                            v_status || ' Debit: ' || v_debit ||
                            ' Credit: ' || v_credit || ' Difference: ' ||
                            v_difference);
     end loop;
     close v_cur;
   end;
  
