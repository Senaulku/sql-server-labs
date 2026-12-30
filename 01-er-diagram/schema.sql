CREATE DATABASE FizikTedaviMerkezi;
GO
USE FizikTedaviMerkezi;
GO

-- 1. Bağımsız ve Temel Tablolar
CREATE TABLE Klinik (
    Klinik_no INT PRIMARY KEY,
    Ad VARCHAR(100) NOT NULL,
    Kat INT,
    SorumluFizyoterapist_id INT -- FK (1:1 Bölüm Başkanı mantığı)
);

CREATE TABLE Fizyoterapist (
    Fizyoterapist_id INT PRIMARY KEY,
    Ad VARCHAR(100) NOT NULL,
    Soyad VARCHAR(100) NOT NULL,
    E_posta VARCHAR(100) UNIQUE NOT NULL, -- U kısıtlaması (Tekil indeks)
    Baslangic_tarihi DATE,
    Klinik_no INT NOT NULL,               -- FK
    SupervizorFizyoterapist_id INT        -- FK (Özyineli/Recursive)
);

CREATE TABLE Uzmanlik_alani (
    Uzmanlik_no INT PRIMARY KEY,
    Ad VARCHAR(100) NOT NULL
);

CREATE TABLE Hasta (
    Hasta_no INT PRIMARY KEY,
    Ad VARCHAR(100) NOT NULL,
    Soyad VARCHAR(100) NOT NULL,
    Dogum_tarihi DATE,
    Tel_no VARCHAR(100) UNIQUE,           -- U kısıtlaması
    Gelis_tarih DATE,
    Klinik_no INT NOT NULL                -- FK
);

CREATE TABLE Hasta_yakini (
    Yakin_id INT PRIMARY KEY,             -- Eklediğimiz yeni PK
    Ad VARCHAR(100) NOT NULL,
    Soyad VARCHAR(100) NOT NULL,
    Derece VARCHAR(100),
    Tel_no VARCHAR(100) UNIQUE,           -- U kısıtlaması
    Hasta_no INT NOT NULL                 -- FK
);

CREATE TABLE Salon (
    Salon_no INT PRIMARY KEY,
    Ad VARCHAR(100) NOT NULL,
    Kapasite INT,
    Kat INT
);

CREATE TABLE Program (
    Program_id INT PRIMARY KEY,
    Ad VARCHAR(100) NOT NULL,
    Yogunluk VARCHAR(100),
    Ucret INT,
    Kontenjan INT,
    Klinik_no INT NOT NULL,               -- FK
    YurutucuFizyoterapist_id INT          -- FK
);

-- 2. Zayıf Varlık (Weak Entity) ve Ara Tablolar (Composite PK)
CREATE TABLE Uzmanlik_alani_Fizyoterapist (
    Fizyoterapist_id INT NOT NULL,
    Uzmanlik_no INT NOT NULL,
    PRIMARY KEY (Fizyoterapist_id, Uzmanlik_no) -- Bileşik Anahtar
);

CREATE TABLE Seans (
    Program_id INT NOT NULL,              -- FK
    Seans_no INT NOT NULL,
    Tarih DATE,
    Baslangic_saati VARCHAR(50),
    Sure VARCHAR(50),
    Salon_no INT,                         -- FK
    PRIMARY KEY (Program_id, Seans_no)    -- Zayıf varlığın Bileşik Anahtarı
);

CREATE TABLE Hasta_Program (
    Hasta_no INT NOT NULL,
    Program_id INT NOT NULL,
    Giris_tarih DATE,
    Iyilesme_duzeyi VARCHAR(100),
    PRIMARY KEY (Hasta_no, Program_id)    -- N:M İlişkisi Bileşik Anahtarı
);

CREATE TABLE Hasta_Program_Seans (
    Hasta_no INT NOT NULL,
    Program_id INT NOT NULL,
    Seans_no INT NOT NULL,
    Katilim_durumu VARCHAR(100),
    Agri_duzeyi INT,
    PRIMARY KEY (Hasta_no, Program_id, Seans_no) -- Üçlü Bileşik Anahtar
);




-- Klinik ve Fizyoterapist Arasındaki Döngüsel/Hiyerarşik İlişkiler
ALTER TABLE Klinik 
ADD CONSTRAINT FK_Klinik_Sorumlu FOREIGN KEY (SorumluFizyoterapist_id) REFERENCES Fizyoterapist(Fizyoterapist_id);

ALTER TABLE Fizyoterapist 
ADD CONSTRAINT FK_Fizyo_Klinik FOREIGN KEY (Klinik_no) REFERENCES Klinik(Klinik_no);

ALTER TABLE Fizyoterapist 
ADD CONSTRAINT FK_Fizyo_Supervizor FOREIGN KEY (SupervizorFizyoterapist_id) REFERENCES Fizyoterapist(Fizyoterapist_id); -- Özyineli (Recursive) İlişki

-- Uzmanlık Bağlantıları
ALTER TABLE Uzmanlik_alani_Fizyoterapist 
ADD CONSTRAINT FK_UzmanlikFizyo_Fizyo FOREIGN KEY (Fizyoterapist_id) REFERENCES Fizyoterapist(Fizyoterapist_id);

ALTER TABLE Uzmanlik_alani_Fizyoterapist 
ADD CONSTRAINT FK_UzmanlikFizyo_Uzmanlik FOREIGN KEY (Uzmanlik_no) REFERENCES Uzmanlik_alani(Uzmanlik_no);

-- Hasta, Klinik ve Hasta Yakını Bağlantıları
ALTER TABLE Hasta 
ADD CONSTRAINT FK_Hasta_Klinik FOREIGN KEY (Klinik_no) REFERENCES Klinik(Klinik_no);

ALTER TABLE Hasta_yakini 
ADD CONSTRAINT FK_Yakini_Hasta FOREIGN KEY (Hasta_no) REFERENCES Hasta(Hasta_no);

-- Program Bağlantıları
ALTER TABLE Program 
ADD CONSTRAINT FK_Program_Klinik FOREIGN KEY (Klinik_no) REFERENCES Klinik(Klinik_no);

ALTER TABLE Program 
ADD CONSTRAINT FK_Program_Yurutucu FOREIGN KEY (YurutucuFizyoterapist_id) REFERENCES Fizyoterapist(Fizyoterapist_id);

-- Seans (Zayıf Varlık) Bağlantıları
ALTER TABLE Seans 
ADD CONSTRAINT FK_Seans_Program FOREIGN KEY (Program_id) REFERENCES Program(Program_id);

ALTER TABLE Seans 
ADD CONSTRAINT FK_Seans_Salon FOREIGN KEY (Salon_no) REFERENCES Salon(Salon_no);

-- Hasta-Program (N:M) Bağlantıları
ALTER TABLE Hasta_Program 
ADD CONSTRAINT FK_HP_Hasta FOREIGN KEY (Hasta_no) REFERENCES Hasta(Hasta_no);

ALTER TABLE Hasta_Program 
ADD CONSTRAINT FK_HP_Program FOREIGN KEY (Program_id) REFERENCES Program(Program_id);

-- Seans Yoklaması (Üçlü Bağlantı - İleri Düzey SQL)
-- Not: Bu tablo hem Hasta_Program (kayıt) hem de Seans (takvim) tablolarına bağımlıdır.
ALTER TABLE Hasta_Program_Seans 
ADD CONSTRAINT FK_HPS_HastaProgram FOREIGN KEY (Hasta_no, Program_id) REFERENCES Hasta_Program(Hasta_no, Program_id);

ALTER TABLE Hasta_Program_Seans 
ADD CONSTRAINT FK_HPS_Seans FOREIGN KEY (Program_id, Seans_no) REFERENCES Seans(Program_id, Seans_no);
