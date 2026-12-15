--INDEX-ler
--indexi adeten foreign key ve where-de istifade olunan filtr syutunlarina tetbiq edirler:

--indexden evvel performans analizi edek:
select je_header_id, count(*) as line_count
  from gl_je_lines
 group by je_header_id
 order by line_count;

--statistikalari yenileyek:
begin
  dbms_stats.gather_table_stats(user,'GL_JE_HEADERS');
  dbms_stats.gather_table_stats(user,'GL_JE_LINES');
  end;

--indi icra planina baxaq:
explain plan for
select l.je_line_id,
 l.je_header_id,
l.account_id,
 l.debit_amount, 
 l.credit_amount
from gl_je_lines l
where l.je_header_id=101;

--icra planini gosterek:
select * from table(dbms_xplan.display);


--INDEX yaratdiqdan sonra performans analizi:
create index idx_je_header
on gl_je_lines(je_header_id);
--statistikalari yenileyek:
begin
  dbms_stats.gather_table_stats(user,'GL_JE_HEADERS',cascade => true);
  dbms_stats.gather_table_stats(user,'GL_JE_LINES',cascade => true);
  end;
 

explain plan for
select l.je_line_id, 
l.je_header_id,
l.account_id, 
l.debit_amount, 
l.credit_amount
from gl_je_lines l
where l.je_header_id=101;

--icra planini gosterek:
select * from table(dbms_xplan.display);
  
/*Netice: GL_JE_LINES cedvelinin je_header_id xarici acar sutununda indeks yaradilmisdir. Indeks yaradildiqdan sonra
Oracle indeks diapazonu uzre axtarisdan(INDEX_RANGE_SCAN) istifade etmisdir. Neticede sorgunun texmini icra xerci(cost)
3-den 2-ye enmisdir.*/

--basqa numune
EXPLAIN PLAN FOR
SELECT ap_invoice_id,
 ap_due_date
FROM ap_invoices_all
WHERE ap_due_date =  '05-jan-2026';

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY);

--index yaradaq
CREATE  INDEX idx_je_date
ON ap_invoices_all(ap_due_date);

--statistikani yenileyek
begin
  dbms_stats.gather_table_stats(user,'AP_INVOICES_ALL',cascade => true);
  end;
  
EXPLAIN PLAN FOR
SELECT ap_invoice_id,
 ap_due_date
FROM ap_invoices_all
WHERE ap_due_date =  '05-jan-2026';

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY);

/*Neticede gorerik ki,index tetbiq etmezden evvel table access full scan secilmisdi. Index tetbiq edildikden sonra
ise due_date sutunu uzre yaradilan indexe gore scan secildi, cost deyeri ise 3-den 2-ye dusdu.*/
