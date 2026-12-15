--TABLE SCRIPTS
--GL_ACCOUNTS
CREATE TABLE GL_ACCOUNTS (
    account_id NUMBER primary key,
    account_code VARCHAR2(20) unique,
    account_name VARCHAR2(100) not null,
    account_type VARCHAR2(30) not null,
    normal_balance VARCHAR2(10) not null,
    is_active CHAR(1) DEFAULT 'Y',

    CONSTRAINT chk_gl_account_type
        CHECK (account_type IN
        ('ASSET', 'LIABILITY', 'EQUITY', 'REVENUE', 'EXPENSE')),
    CONSTRAINT chk_normal_balance
        CHECK (normal_balance IN ('DEBIT', 'CREDIT')),
    CONSTRAINT chk_gl_active CHECK (is_active IN ('Y', 'N'))
);

--GL_JE_HEADERS
CREATE TABLE gl_je_headers (
    je_header_id NUMBER primary key,
    journal_name VARCHAR2(100),
    journal_category VARCHAR2(50),
    je_source varchar2(20),
    journal_date DATE,
    currency_code VARCHAR2(3),
    description VARCHAR2(300),
    status VARCHAR2(20) DEFAULT 'UNPOSTED',
    posted_date date,
    creation_date DATE DEFAULT SYSDATE,
   
    CONSTRAINT chk_journal_status
        CHECK (status IN ('UNPOSTED', 'POSTED'))
);


--SUPPLIERS

CREATE TABLE AP_SUPPLIERS (
    supplier_id NUMBER primary key,
    supplier_code VARCHAR2(30) unique,
    supplier_name VARCHAR2(150) not null,
    email VARCHAR2(100),
    phone_number VARCHAR2(30),
    address VARCHAR2(250),
    city VARCHAR2(50),
    supplier_status VARCHAR2(20) DEFAULT 'ACTIVE',


    CONSTRAINT chk_supplier_status
        CHECK (supplier_status IN ('ACTIVE', 'INACTIVE'))
);

--AR_CUSTOMERS
CREATE TABLE AR_CUSTOMERS (
    customer_id NUMBER primary key,
    customer_code VARCHAR2(30) unique,
    customer_name VARCHAR2(150) not null,
    email VARCHAR2(100),
    phone_number VARCHAR2(30),
    address VARCHAR2(250),
    city VARCHAR2(50),
    customer_status VARCHAR2(20) DEFAULT 'ACTIVE',
    
    


    CONSTRAINT chk_customer_status
        CHECK (customer_status IN ('ACTIVE', 'INACTIVE'))
);

--GL_JE_LINES
CREATE TABLE GL_JE_LINES (
    je_line_id NUMBER primary key,
    je_header_id NUMBER not null ,
    line_number NUMBER not null ,
    account_id number not null,   
    description VARCHAR2(300),
    debit_amount NUMBER(15,2) DEFAULT 0 not null,
    credit_amount NUMBER(15,2) DEFAULT 0 not null,
   

    CONSTRAINT fk_je_lines_header
        FOREIGN KEY (je_header_id)
        REFERENCES GL_JE_HEADERS(je_header_id),
        
          CONSTRAINT uq_je_line
        UNIQUE (je_header_id, line_number),

    CONSTRAINT chk_je_amount
        CHECK (
            (debit_amount > 0 AND credit_amount = 0)
            OR (credit_amount > 0 AND debit_amount = 0)),
    constraint fk_ac_id foreign key(account_id)
    references gl_accounts(account_id)        
  
);


--AP_INVOICES_ALL

CREATE TABLE AP_INVOICES_ALL (
    ap_invoice_id NUMBER primary key,
    ap_invoice_code VARCHAR2(50),
    supplier_id NUMBER not null,
    ap_invoice_date DATE,
    ap_due_date DATE,
    ap_invoice_amount NUMBER(15,2) not null,
    ap_paid_amount NUMBER(15,2) DEFAULT 0,
    currency_code VARCHAR2(3),
    payment_status VARCHAR2(20) DEFAULT 'UNPAID',

    CONSTRAINT fk_ap_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES AP_SUPPLIERS(supplier_id),
        
         CONSTRAINT uq_ap_invoice
        UNIQUE (supplier_id, ap_invoice_code),

 
    CONSTRAINT chk_ap_amount
        CHECK (
            ap_invoice_amount > 0
            AND ap_paid_amount >= 0
            AND ap_paid_amount <= ap_invoice_amount
        ),

    CONSTRAINT chk_ap_status
        CHECK (payment_status IN
            ('UNPAID', 'INCOMPLETE', 'PAID'))
);



--AR_INVOICES_ALL

CREATE TABLE AR_INVOICES_ALL (
    ar_invoice_id NUMBER primary key,
    ar_invoice_code VARCHAR2(50),
    customer_id NUMBER not null,
    ar_invoice_date DATE,
    ar_due_date DATE,
    ar_invoice_amount NUMBER(15,2) not null,
    ar_received_amount NUMBER(15,2) DEFAULT 0,
    currency_code VARCHAR2(3),
    payment_status VARCHAR2(20) DEFAULT 'UNPAID',
    
    CONSTRAINT fk_ar_customer
        FOREIGN KEY (customer_id)
        REFERENCES AR_CUSTOMERS(customer_id),
        
         CONSTRAINT uq_ar_invoice
        UNIQUE (customer_id, ar_invoice_code),

    CONSTRAINT chk_ar_amount
        CHECK (
            ar_invoice_amount > 0
            AND ar_received_amount >= 0
            AND ar_received_amount <= ar_invoice_amount
        ),

    CONSTRAINT chk_ar_status
        CHECK (payment_status IN
            ('UNPAID', 'INCOMPLETE', 'PAID'))
);
