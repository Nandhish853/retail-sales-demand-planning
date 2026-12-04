-- Project 2: Corporación Favorita Retail Sales & Demand Planning
-- Script 01: PostgreSQL Schema (Exact Official Kaggle 2021 Schema)

CREATE SCHEMA IF NOT EXISTS retail_raw;
SET search_path TO retail_raw;

DROP TABLE IF EXISTS train_sales, stores, oil, holidays_events, transactions CASCADE;

CREATE TABLE stores (
    store_nbr INT PRIMARY KEY,
    city      VARCHAR(80) NOT NULL,
    state     VARCHAR(80) NOT NULL,
    type      CHAR(1) NOT NULL,
    cluster   INT NOT NULL
);

CREATE TABLE train_sales (
    id          BIGINT PRIMARY KEY,
    date        DATE NOT NULL,
    store_nbr   INT NOT NULL REFERENCES stores(store_nbr),
    family      VARCHAR(80) NOT NULL,
    sales       DOUBLE PRECISION NOT NULL CHECK (sales >= 0),
    onpromotion INT NOT NULL CHECK (onpromotion >= 0)
);

CREATE TABLE oil (
    date       DATE PRIMARY KEY,
    dcoilwtico DOUBLE PRECISION
);

CREATE TABLE holidays_events (
    date        DATE NOT NULL,
    type        VARCHAR(30) NOT NULL,
    locale      VARCHAR(30) NOT NULL,
    locale_name VARCHAR(80) NOT NULL,
    description VARCHAR(150) NOT NULL,
    transferred BOOLEAN NOT NULL
);

CREATE TABLE transactions (
    date         DATE NOT NULL,
    store_nbr    INT NOT NULL REFERENCES stores(store_nbr),
    transactions INT NOT NULL,
    PRIMARY KEY (date, store_nbr)
);

CREATE INDEX idx_train_date_store ON train_sales(date, store_nbr);
CREATE INDEX idx_train_family     ON train_sales(family);
