
--PACKAGE-LER
 --Jurnal emeliyyatlari ile bagli operations packagesi yaradaq
 --Specification:
 create or replace package pkg_gl_operations
 as
 procedure check_unbalanced_lines;
 procedure set_posted_journal(p_je_header_id number);
 procedure set_journal_validation(
p_je_header_id number);
function get_balance(
p_account_id number,
p_start_date date,
p_end_date date)
return number;
function get_jl_difference(
 p_je_header_id number)
 return number;
 function check_journal_balance(p_je_header_id number)
  return varchar2;
  function get_unbalanced_journals
return sys_refcursor;

--Body:
create or replace package body pkg_gl_operations as
  procedure check_unbalanced_lines as
    v_count number;
  begin
    select count(*)
      into v_count
      from (select h.je_header_id
              from gl_je_headers h
              join gl_je_lines l
                on h.je_header_id = l.je_header_id
             where h.status = 'POSTED'
             group by h.je_header_id
            having sum(l.debit_amount) != sum(l.credit_amount));
  
    if v_count = 0 then
      dbms_output.put_line('all journal are balanced');
    else
      dbms_output.put_line('unbalanced journals count: ' || v_count);
    end if;
  end;
  procedure set_posted_journal(p_je_header_id number) as
    v_count  number;
    v_debit  number;
    v_credit number;
    v_status varchar2(20);
  begin
    select status
      into v_status
      from gl_je_headers
     where je_header_id = p_je_header_id
       for update;
  
    if v_status = 'POSTED' then
      raise_application_error(-20001,
                              'only unposted journals can be posted');
    end if;
  
    select count(*), sum(debit_amount), sum(credit_amount)
      into v_count, v_debit, v_credit
      from gl_je_lines
     where je_header_id = p_je_header_id;
  
    if v_count < 2 then
      raise_application_error(-20003,
                              'GL_JE_LINES must contain at least two lines');
    end if;
  
    if v_debit != v_credit then
      raise_application_error(-20009,
                              'Debit and credit are not equal, so it cant be posted');
    end if;
  
    update gl_je_headers
       set status = 'POSTED', posted_date = sysdate
     where je_header_id = p_je_header_id;
    dbms_output.put_line('Status was changed to posted successfully');
  
  end;
  procedure set_journal_validation(p_je_header_id number) is
    v_status       varchar2(20);
    v_line_count   number;
    v_total_debit  number;
    v_total_credit number;
    v_difference   number;
  begin
    select status
      into v_status
      from gl_je_headers
     where je_header_id = p_je_header_id;
  
    select count(*), sum(debit_amount), sum(credit_amount)
      into v_line_count, v_total_debit, v_total_credit
      from gl_je_lines
     where je_header_id = p_je_header_id;
  
    if v_line_count = 0 then
      raise_application_error(-20009, 'no lines');
    
    elsif v_total_debit != v_total_credit then
      v_difference := v_total_debit - v_total_credit;
    
      raise_application_error(-20031,
                              'Journal is unbalanced! The difference: ' ||
                              v_difference);
    
    else
      dbms_output.put_line('Journal is balanced');
    end if;
  
  exception
    when no_data_found then
      raise_application_error(-20013, 'Journal ID does not exist');
  end;
  function get_balance(p_account_id number,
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
  function get_jl_difference(p_je_header_id number) return number is
    v_difference number;
  begin
    select nvl(sum(debit_amount), 0) - nvl(sum(credit_amount), 0)
      into v_difference
      from gl_je_lines
     where je_header_id = p_je_header_id;
  
    return v_difference;
  end;
  function check_journal_balance(p_je_header_id number) return varchar2 is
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
  function get_unbalanced_journals return sys_refcursor is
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
end;
/
--Techizatci ve musterilerle elaqeli prosedur ve funksiyalari ise PKG_AP_AR package-ine salaq
--Specification:
create or replace package pkg_ap_ar
as 
procedure pay_invoice(p_invoice_id number,
                                          p_amount     number);
function get_supplier_outstanding(
 p_supplier_id number)
 return number ;  
 function get_ar_outstanding(
 p_ar_invoice_id number)
 return number;  
 function get_customer_outstanding(p_customer_id number)
 return number;                                    

--Body:
create or replace package body pkg_ap_ar as
  procedure pay_invoice(p_invoice_id number, p_amount number) is
    v_invoice_amount number;
    v_paid_amount    number;
  begin
    if p_amount <= 0 then
      raise_application_error(-20027, 'negative amount!');
    end if;
  
    select ap_invoice_amount, ap_paid_amount
      into v_invoice_amount, v_paid_amount
      from ap_invoices_all
     where ap_invoice_id = p_invoice_id
       for update;
  
    if v_paid_amount + p_amount > v_invoice_amount then
      raise_application_error(-20028, 'The amount exceeds invoiceamount');
    end if;
  
    update ap_invoices_all
       set ap_paid_amount = ap_paid_amount + p_amount,
           payment_status = case
                              when ap_paid_amount + p_amount =
                                   ap_invoice_amount then
                               'PAID'
                              else
                               'INCOMPLETE'
                            end
     where ap_invoice_id = p_invoice_id;
  
  exception
    when no_data_found then
      raise_application_error(-20030, 'This id doesnt exist');
    when others then
      rollback;
      raise;
  end;
  function get_supplier_outstanding(p_supplier_id number) return number is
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
  function get_ar_outstanding(p_ar_invoice_id number) return number is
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
  function get_customer_outstanding(p_customer_id number) return number is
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
end;
