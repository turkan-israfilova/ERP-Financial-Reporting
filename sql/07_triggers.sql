--TRIGGERS 
 --muhasibat jurnalinda posted olunmus setirlerin deyisidirilmesine imkan vermiyen trigger yaradaq:
create or replace trigger trig_change_headers
  before update or delete on gl_je_headers
  for each row
begin
  if :old.status = 'POSTED' then
    raise_application_error(-20007, 'Posted lines cant be changed');
  end if;
end;
/
update gl_je_headers
set status='POSTED'
where je_header_id=1;

--jurnali posted edilmezden evvel yoxlanmasi ucun trigger de yarada bilerik:
create or replace trigger trig_post_journal
  before update on gl_je_headers
  for each row
declare
  v_count  number;
  v_debit  number;
  v_credit number;
begin
  if :new.status = 'POSTED' and :old.status != 'POSTED' then
  
    select count(*), nvl(sum(debit_amount), 0), nvl(sum(credit_amount), 0)
      into v_count, v_debit, v_credit
      from gl_je_lines
     where je_header_id = :new.je_header_id;
  
    if v_count < 2 then
      raise_application_error(-20003,
                              'GL_JE_LINES must contain at least two lines');
    end if;
  
    if v_debit != v_credit then
      raise_application_error(-20009,
                              'Debit and credit are not equal, so it cant be psoted');
    end if;
  
  end if;
end;
/
--AP fakturalarinda odenis edildikde odenis statusunu avtomatik deyisen trigger yaradaq:
create or replace trigger trig_ap_payment_status
  before update or insert on ap_invoices_all
  for each row
begin
  if :new.ap_paid_amount < 0 or
     :new.ap_paid_amount > :new.ap_invoice_amount then
    raise_application_error(-20034, 'Invalid amount');
  end if;

  if :new.ap_paid_amount = 0 then
    :new.payment_status := 'UNPAID';
  
  elsif :new.ap_paid_amount < :new.ap_invoice_amount then
    :new.payment_status := 'INCOMPLETE';
  
  else
    :new.payment_status := 'PAID';
  end if;
end;
 /     
 --AR fakturalarinda odenis edildikde odenis statusunu avtomatik deyisen trigger yaradaq:
 
create or replace trigger trig_ar_payment_status
  before update or insert on ar_invoices_all
  for each row
begin
  if :new.ar_received_amount < 0 or
     :new.ar_received_amount > :new.ar_invoice_amount then
    raise_application_error(-20035, 'Invalid amount');
  end if;

  if :new.ar_received_amount = 0 then
    :new.payment_status := 'UNPAID';
  
  elsif :new.ar_received_amount < :new.ar_invoice_amount then
    :new.payment_status := 'INCOMPLETE';
  
  else
    :new.payment_status := 'PAID';
  end if;
end;
/
