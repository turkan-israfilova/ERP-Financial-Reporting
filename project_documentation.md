/*Bütün fərziyyələr və istifadə olunan məntiq sənədləşdirilməsi:
1.Yalnız POSTED jurnallar hesabatlara daxil edilir. UNPOSTED jurnallar maliyyə hesabatlarında nəzərə alınmır.
2.Debit və Credit balanslı olmalıdır. Hər balanslı journal entry üçün ümumi debit ümumi credit-ə bərabər olmalıdır.
3.AP Outstanding - Invoice Amount − Paid Amount
4.AR Outstanding - Invoice Amount − Received Amount
5.Maliyyə dövrü - Hesabatlarda YYYY-MM formatından istifadə olunur.
6.Niyə JOIN istifadə edilmişdir? - JOIN müxtəlif cədvəllərdə saxlanılan əlaqəli məlumatları birləşdirmək üçün istifadə olunur.
ERP layihəsində məlumatlar normallaşdırılmış cədvəllərdə saxlanılır. Məsələn, GL_JE_HEADERS jurnalın ümumi məlumatlarını,
 GL_JE_LINES jurnalın əməliyyat sətirlərini, GL_ACCOUNTS isə hesablar haqqında məlumatları saxlayır.
Bu cədvəlləri JOIN vasitəsilə əlaqələndirərək vahid hesabat əldə etmək mümkündür.
7.Niyə hesabatlarda WHERE status = 'POSTED' şərti istifadə edilmişdir?:
ERP sistemində jurnal qeydləri əvvəlcə UNPOSTED statusunda ola bilər. Bu qeydlər hələ təsdiqlənərək maliyyə uçotuna 
daxil edilməmişdir.
POSTED statusu isə jurnalın təsdiqləndiyini və maliyyə uçotuna daxil edildiyini göstərir.
Buna görə maliyyə hesabatlarında yalnız POSTED statuslu jurnallar nəzərə alınır.
8.Niyə balanssız jurnal qeydləri ayrıca Log cədvəlində saxlanılır?:
Mühasibat uçotunun əsas prinsiplərindən biri hər jurnal əməliyyatı üzrə ümumi debit məbləğinin ümumi credit 
məbləğinə bərabər olmasıdır.
Balanssız jurnal qeydləri maliyyə hesabatlarında istifadə edilməməli və ayrıca izlənilməlidir.
Layihədə UNBALANCED_LINE_LOG cədvəli balanssız jurnal qeydləri haqqında məlumatları saxlamaq üçün yaradılmışdır.
9.Niyə Materialized View yaradılmışdır?:
Materialized View sorğunun nəticəsini fiziki olaraq saxlayır və lazım olduqda yenilənir.
Layihədə MV_SUMMARY Materialized View maliyyə məlumatlarının ümumiləşdirilmiş nəticələrini saxlamaq üçün yaradılmışdır.
10.Niyə Function istifadə edilmişdir?:
Function müəyyən bir hesablama və ya əməliyyat nəticəsini qaytarmaq üçün istifadə olunur.
Layihədə Function-lar maliyyə hesablamalarını ayrıca idarə etmək və təkrar istifadə etmək məqsədilə yaradılmışdır.
11.Niyə Procedure istifadə edilmişdir?
Procedure müəyyən əməliyyatları yerinə yetirmək üçün istifadə olunur. Function-dan fərqli olaraq, 
  əsas məqsədi mütləq bir nəticə qaytarmaq deyil, konkret prosesi icra etməkdir.
Layihədə Procedure-lər maliyyə əməliyyatlarının idarə edilməsi və məlumatların emalı üçün istifadə edilmişdir. Məsələn,
Jurnal qeydlərinin emalı, məlumatların əlavə edilməsi və yenilənməsi, müəyyən biznes proseslərinin avtomatlaşdırılması,
xətalar zamanı EXCEPTION vasitəsilə xətaların idarə olunması.
12.Niyə Trigger istifadə edilmişdir?
Trigger cədvəldə müəyyən hadisə baş verdikdə avtomatik işə düşən PL/SQL blokudur.
Layihədə Trigger-lər maliyyə məlumatlarının düzgünlüyünü və biznes qaydalarının qorunmasını təmin 
etmək üçün istifadə edilmişdir, məs:
Balanssız jurnalın POSTED edilməsinin qarşısını almaq; POSTED statuslu jurnal qeydlərinin dəyişdirilməsini və 
silinməsini məhdudlaşdırmaq.
13.Niyə Package istifadə edilmişdir?
Package əlaqəli Function və Procedure-ləri vahid struktur daxilində birləşdirmək və
eyni funksionallığa aid prosedur və funksiyaları birlikdə idarə etmək üçün istifadə olunur.
14. Niyə DBMS_SCHEDULER istifadə edilmişdir?
DBMS_SCHEDULER müəyyən əməliyyatların əvvəlcədən təyin olunmuş vaxtlarda avtomatik icrasını təmin edir, bu da əl ilə
müdaxilə ehtiyacını kifayət qədər azaldaraq işlərn icrasını rahatlaşdırır.
Layihədə Scheduler maliyyə məlumatlarının müntəzəm yoxlanılması və Materialized View-un yenilənməsi üçün istifadə edilmişdir.*/
