CREATE DATABASE KampEkipmanKiralama;
GO
USE KampEkipmanKiralama;
GO

CREATE TABLE Ekipman (
    EkipmanID       INT NOT NULL,
    UrunKodu         CHAR(10) NOT NULL,
    EkipmanAdi       VARCHAR(150) NOT NULL,
    KisiKapasitesi   INT NULL,
    AgirlikGram      INT NULL,
    KategoriID       INT NOT NULL
);

CREATE TABLE Kategori (
    KategoriID        INT NOT NULL,
    KategoriAdi       VARCHAR(50) NOT NULL,
    UstKategoriID     INT NULL
);

CREATE TABLE EkipmanTedarikci (
    EkipmanID        INT NOT NULL,
    TedarikciID      INT NOT NULL,
    TeslimSuresiGun  INT NOT NULL
);

CREATE TABLE Birim (
    EkipmanID   INT  NOT NULL,
    BirimNo     INT NOT NULL,
    Barkod      VARCHAR(10) NOT NULL,
    AlisFiyati  DECIMAL(8,2) NULL,
    DepoID      INT NOT NULL
);

CREATE TABLE Musteri (
    MusteriID    INT NOT NULL,
    Ad           VARCHAR(50) NOT NULL,
    Soyad        VARCHAR(50) NOT NULL,
    Cinsiyet     CHAR(1) NULL,
    Eposta       VARCHAR(100) NULL,
    KayitTarihi  DATE NOT NULL
);

CREATE TABLE Tedarikci (
    TedarikciID  INT NOT NULL,
    FirmaAdi     VARCHAR(50) NOT NULL,
    YetkiliKisi  VARCHAR(50) NOT NULL,
    Ulke         VARCHAR(30) NULL
);

CREATE TABLE Kiralama (
    KiralamaID  INT NOT NULL,
    MusteriID   INT NOT NULL,
    EkipmanID   INT NOT NULL,
    BirimNo     INT NOT NULL,
    CalisanID   INT NOT NULL,
    BaslangicTarihi  DATE NOT NULL,
    PlanlananBitisTarihi  DATE NOT NULL,
    TeslimTarihi  DATE NULL,
    HasarUcreti  Decimal(6,2)  NULL
);

CREATE TABLE Calisan (
    CalisanID  INT NOT NULL,
    Ad     VARCHAR(50) NOT NULL,
    Soyad  VARCHAR(50) NOT NULL,
    Gorev  VARCHAR(30) NULL,
    IseBaslamaTarihi  DATE NOT NULL,
    DepoID INT NOT NULL
);

CREATE TABLE Depo (
    DepoID  INT NOT NULL,
    DepoAdi    VARCHAR(50) NOT NULL,
    Sehir  VARCHAR(30) NOT NULL,
    Telefon  CHAR(11) NULL,
    SorumluID INT NOT NULL
);


ALTER TABLE Kategori         ADD CONSTRAINT PK_Kategori         PRIMARY KEY (KategoriID);
ALTER TABLE Ekipman          ADD CONSTRAINT PK_Ekipman          PRIMARY KEY (EkipmanID);
ALTER TABLE EkipmanTedarikci ADD CONSTRAINT PK_EkipmanTedarikci PRIMARY KEY (EkipmanID, TedarikciID);
ALTER TABLE Musteri          ADD CONSTRAINT PK_Musteri          PRIMARY KEY (MusteriID);
ALTER TABLE Birim            ADD CONSTRAINT PK_Birim            PRIMARY KEY (EkipmanID, BirimNo);
ALTER TABLE Tedarikci        ADD CONSTRAINT PK_Tedarikci        PRIMARY KEY (TedarikciID);
ALTER TABLE Kiralama         ADD CONSTRAINT PK_Kiralama         PRIMARY KEY (KiralamaID);
ALTER TABLE Calisan          ADD CONSTRAINT PK_Calisan          PRIMARY KEY (CalisanID);
ALTER TABLE Depo             ADD CONSTRAINT PK_Depo             PRIMARY KEY (DepoID);

ALTER TABLE Kategori
    ADD CONSTRAINT FK_Kategori_UstKategori FOREIGN KEY (UstKategoriID) REFERENCES Kategori(KategoriID);

ALTER TABLE Ekipman
    ADD CONSTRAINT FK_Ekipman_Kategori FOREIGN KEY (KategoriID) REFERENCES Kategori(KategoriID);

ALTER TABLE EkipmanTedarikci
    ADD CONSTRAINT FK_EkipmanTedarikci_Ekipman FOREIGN KEY (EkipmanID) REFERENCES Ekipman(EkipmanID);

ALTER TABLE EkipmanTedarikci
    ADD CONSTRAINT FK_EkipmanTedarikci_Tedarikci FOREIGN KEY (TedarikciID) REFERENCES Tedarikci(TedarikciID);
    
ALTER TABLE Birim
    ADD CONSTRAINT FK_Birim_Depo FOREIGN KEY (DepoID) REFERENCES Depo(DepoID);

ALTER TABLE Birim
    ADD CONSTRAINT FK_Birim_Ekipman FOREIGN KEY (EkipmanID) REFERENCES Ekipman(EkipmanID);

ALTER TABLE Calisan
    ADD CONSTRAINT FK_Calisan_Depo FOREIGN KEY (DepoID) REFERENCES Depo(DepoID);

ALTER TABLE Depo
    ADD CONSTRAINT FK_Depo_Sorumlu FOREIGN KEY (SorumluID) REFERENCES Calisan(CalisanID);

ALTER TABLE Kiralama
    ADD CONSTRAINT FK_Kiralama_Musteri FOREIGN KEY (MusteriID) REFERENCES Musteri(MusteriID);

ALTER TABLE Kiralama
    ADD CONSTRAINT FK_Kiralama_Calisan FOREIGN KEY (CalisanID) REFERENCES Calisan(CalisanID);

ALTER TABLE Kiralama
    ADD CONSTRAINT FK_Kiralama_Birim FOREIGN KEY (EkipmanID, BirimNo) REFERENCES Birim(EkipmanID, BirimNo);
