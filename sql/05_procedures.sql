--PROCEDURES
--balansi pozulmus jurnallarin olub-olmadigini askar eden procedure yazaq:
create or replace procedure check_unbalanced_lines as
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
/    
 --proceduru cagiraq   
    begin
      check_unbalanced_lines;
      end;
      
 --eger gl_lines cedvelinde iki line varsa, total debit=total credit-dirse statusu posted etmeye icaze veren
--procedure yaradaq
create or replace procedure set_posted_journal(p_je_header_id number) as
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
    raise_application_error(-20001, 'only unposted journals can be posted');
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
/
begin
  set_posted_journal(p_je_header_id => 271);
  end;
select * from gl_je_headers

/*Indi ise journal_validation proseduru yazaq(real business proseduru),
hansiki jurnal balanssizdirsa posting etmeye icaze vermesin, error cixarsin*/
create or replace procedure set_journal_validation(p_je_header_id number) is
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
 /
 begin
   set_journal_validation(p_je_header_id => 4);
   end;

--techizatciya odenis edildikde paid_amount sutununu yenileyen procedure yaradaq
  select * from ap_invoices_all
  create or replace procedure pay_invoice(p_invoice_id number,
                                          p_amount     number) is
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
 /
begin
  pay_invoice(p_invoice_id => 1, p_amount => 200);
  end;
 
