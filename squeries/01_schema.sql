USE OSAGO;
GO

CREATE SCHEMA osago;
GO

-- 1. Типы клиентов
CREATE TABLE osago.ClientTypes (
    client_type_id int IDENTITY PRIMARY KEY,
    type_name nvarchar(50) NOT NULL UNIQUE
);

-- 2. Клиенты
CREATE TABLE osago.Clients (
    client_id int IDENTITY PRIMARY KEY,
    client_type_id int NOT NULL,
    full_name nvarchar(255) NOT NULL,
    inn varchar(12),
    passport_number varchar(10),
    ogrn varchar(13),
    phone varchar(20),
    email varchar(100),
    address nvarchar(255),
    created_at datetime2 NOT NULL DEFAULT SYSDATETIME(),
    archived_at datetime2,

    CHECK (archived_at IS NULL OR archived_at >= created_at)
);

-- 3. Категории транспортных средств
CREATE TABLE osago.VehicleCategories (
    category_id int IDENTITY PRIMARY KEY,
    category_code varchar(10) NOT NULL UNIQUE,
    category_name nvarchar(100) NOT NULL
);

-- 4. Транспортные средства
CREATE TABLE osago.Vehicles (
    vehicle_id int IDENTITY PRIMARY KEY,
    category_id int NOT NULL,
    vin varchar(17) NOT NULL UNIQUE,
    brand nvarchar(50) NOT NULL,
    model nvarchar(50) NOT NULL,
    manufacture_year smallint NOT NULL,
    registration_number varchar(15),
    engine_power decimal(7, 2),

    CHECK (LEN(vin) = 17),
    CHECK (manufacture_year > 0),
    CHECK (engine_power IS NULL OR engine_power > 0)
);

-- 5. История владения транспортом
CREATE TABLE osago.VehicleOwnerships (
    ownership_id int IDENTITY PRIMARY KEY,
    vehicle_id int NOT NULL,
    client_id int NOT NULL,
    start_date date NOT NULL,
    end_date date,

    UNIQUE (vehicle_id, start_date),
    CHECK (end_date IS NULL OR end_date >= start_date)
);

-- 6. Законодательные акты
CREATE TABLE osago.LegalActs (
    legal_act_id int IDENTITY PRIMARY KEY,
    act_number nvarchar(50) NOT NULL,
    act_name nvarchar(255) NOT NULL,
    issuing_authority nvarchar(150) NOT NULL,
    adoption_date date NOT NULL,
    effective_date date NOT NULL,
    expiration_date date,
    document_text nvarchar(max) NOT NULL,
    document_url varchar(500),

    UNIQUE (issuing_authority, act_number, adoption_date),
    CHECK (expiration_date IS NULL OR expiration_date >= effective_date)
);

-- 7. Базовые тарифы
CREATE TABLE osago.BaseTariffs (
    tariff_id int IDENTITY PRIMARY KEY,
    category_id int NOT NULL,
    client_type_id int NOT NULL,
    legal_act_id int NOT NULL,
    tariff_code varchar(30) NOT NULL,
    base_rate decimal(12, 2) NOT NULL,
    valid_from date NOT NULL,
    valid_to date,

    UNIQUE (category_id, client_type_id, tariff_code, valid_from),
    CHECK (base_rate > 0),
    CHECK (valid_to IS NULL OR valid_to >= valid_from)
);

-- 8. Статусы страховых договоров
CREATE TABLE osago.PolicyStatuses (
    policy_status_id int IDENTITY PRIMARY KEY,
    status_name nvarchar(50) NOT NULL UNIQUE
);

-- 9. Страховые договоры
CREATE TABLE osago.Policies (
    policy_id int IDENTITY PRIMARY KEY,
    policy_number varchar(30) NOT NULL UNIQUE,
    policyholder_id int NOT NULL,
    ownership_id int NOT NULL,
    tariff_id int NOT NULL,
    policy_status_id int NOT NULL,

    kbm decimal(6, 3) NOT NULL DEFAULT 1,
    kt  decimal(6, 3) NOT NULL DEFAULT 1,
    kvs decimal(6, 3) NOT NULL DEFAULT 1,
    km  decimal(6, 3) NOT NULL DEFAULT 1,
    ko  decimal(6, 3) NOT NULL DEFAULT 1,
    ks  decimal(6, 3) NOT NULL DEFAULT 1,

    conclusion_date date NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,

    CHECK (end_date >= start_date),
    CHECK (kbm > 0 AND kt > 0 AND kvs > 0 AND km > 0 AND ko > 0 AND ks > 0)
);

-- 10. Статусы страховых случаев
CREATE TABLE osago.ClaimStatuses (
    claim_status_id int IDENTITY PRIMARY KEY,
    status_name nvarchar(50) NOT NULL UNIQUE
);

-- 11. Страховые случаи
CREATE TABLE osago.InsuranceClaims (
    claim_id int IDENTITY PRIMARY KEY,
    claim_number varchar(30) NOT NULL UNIQUE,
    policy_id int NOT NULL,
    claim_status_id int NOT NULL,
    accident_date datetime2 NOT NULL,
    registration_date datetime2 NOT NULL,
    accident_location nvarchar(255) NOT NULL,
    injured_party_name nvarchar(255) NOT NULL,
    description nvarchar(max),
    damage_amount decimal(12, 2),

    CHECK (registration_date >= accident_date),
    CHECK (damage_amount IS NULL OR damage_amount >= 0)
);

-- 12. Страховые выплаты
CREATE TABLE osago.InsurancePayments (
    payment_id int IDENTITY PRIMARY KEY,
    claim_id int NOT NULL,
    payment_date date NOT NULL,
    payment_amount decimal(12, 2) NOT NULL,
    payment_document varchar(50) NOT NULL UNIQUE,

    CHECK (payment_amount > 0)
);