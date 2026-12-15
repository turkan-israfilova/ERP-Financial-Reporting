--JOBLAR
--her seher saat 9-da materialized viewnu yenileyen job yaradaq:
begin
  dbms_scheduler.create_job(job_name   => 'Job_REFRESH_MV_SUMMARY',
                            job_type   => 'plsql_block',
                            job_action => 'begin
  dbms_mview.refresh(''mv_summary'',''C'');
  end;',
                            
                            start_date      => systimestamp,
                            repeat_interval => 'freq=daily; byhour=9; byminute=0; bysecond=0',
                            
                            enabled  => true,
                            comments => 'Daily refresh on mv_summary');
end;
                            

--basqa bir job yaradaq,her gun gl_je_lines cedveline baxsin, balanssiz yaradilan line-lar varsa, onlari 
--unbalanced_line_log cedveline loglasin
create table unbalanced_line_log(
log_id number primary key,
je_header_id number,
total_debit number,
total_credit number,
difference number,
check_date date);

create sequence unbalanced_seq
start with 1
increment by 1;
select unbalanced_seq.nextval from dual;

create or replace procedure log_unbalanced_lines is
begin
  for i in (select je_header_id,
                   sum(debit_amount) total_debit,
                   sum(credit_amount) total_credit
              from gl_je_lines
             group by je_header_id
            having sum(debit_amount) <> sum(credit_amount)) loop
    insert into unbalanced_line_log
      select unbalanced_seq.nextval,
             i.je_header_id,
             i.total_debit,
             i.total_credit,
             i.total_debit - i.total_credit,
             sysdate
        from dual
       where not exists (select 1
                from unbalanced_line_log
               where je_header_id = i.je_header_id);
  end loop;
end;
  
begin
  dbms_scheduler.create_job(job_name   => 'Job_find_unbalanced_lines',
                            job_type   => 'Stored_procedure',
                            job_action => 'log_unbalanced_lines',
                            
                            start_date      => systimestamp,
                            repeat_interval => 'freq=daily; byhour=17; byminute=0; bysecond=0',
                            
                            enabled => true,
                            
                            comments => 'Daily check of unbalanced lines');
end;
   
           


--basqa job numunesi- hergun posted olunmus jurnallarin sayini loglayan job yaradaq
create table daily_posted_log(
log_id number primary key,
posted_count number,
check_date date);

create sequence daily_posted_seq
start with 1
increment by 1;

create or replace procedure log_daily_posted is
  v_count number;
begin
  select count(*) into v_count from gl_je_headers where status = 'POSTED';

  insert into daily_posted_log
  values
    (daily_posted_seq.nextval, v_count, sysdate);
end;
  
--jobu yaradaq
begin
  dbms_scheduler.create_job(job_name   => 'JOB_DAILY_POSTED_LOG',
                            job_type   => 'Stored_procedure',
                            job_action => 'log_daily_posted',
                            
                            start_date      => systimestamp,
                            repeat_interval => 'freq=daily; byhour=8; byminute=0; bysecond=0',
                            
                            enabled => true,
                            
                            comments => 'Daily count of posted journal entries');
end;
                           
