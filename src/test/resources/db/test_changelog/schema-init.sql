--
-- PostgreSQL database dump
--

-- Dumped from database version 9.6.19
-- Dumped by pg_dump version 9.6.0

-- Started on 2023-08-21 14:28:25

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 3260 (class 1262 OID 9804212)
-- Name: rm_robocza_develop; Type: DATABASE; Schema: -; Owner: rm
--

CREATE DATABASE rm_robocza_develop WITH TEMPLATE = template0 ENCODING = 'UTF8' LC_COLLATE = 'en_US.UTF-8' LC_CTYPE = 'en_US.UTF-8';

CREATE ROLE rm WITH NOLOGIN NOSUPERUSER INHERIT NOCREATEDB  NOCREATEROLE NOREPLICATION;
CREATE ROLE pg WITH NOLOGIN NOSUPERUSER INHERIT NOCREATEDB  NOCREATEROLE NOREPLICATION;

ALTER DATABASE rm_robocza_develop OWNER TO rm;

-- \connect rm_robocza_develop
--
-- SET statement_timeout = 0;
-- SET lock_timeout = 0;
-- SET idle_in_transaction_session_timeout = 0;
-- SET client_encoding = 'UTF8';
-- SET standard_conforming_strings = on;
-- SET check_function_bodies = false;
-- SET client_min_messages = warning;
-- SET row_security = off;

--
-- TOC entry 4 (class 2615 OID 9804213)
-- Name: smartloc; Type: SCHEMA; Schema: -; Owner: rm
--

CREATE SCHEMA smartloc;


ALTER SCHEMA smartloc OWNER TO rm;

--
-- TOC entry 1 (class 3079 OID 12387)
-- Name: plpgsql; Type: EXTENSION; Schema: -; Owner: 
--

CREATE EXTENSION IF NOT EXISTS plpgsql WITH SCHEMA pg_catalog;


--
-- TOC entry 3263 (class 0 OID 0)
-- Dependencies: 1
-- Name: EXTENSION plpgsql; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION plpgsql IS 'PL/pgSQL procedural language';


SET search_path = public, pg_catalog;

--
-- TOC entry 673 (class 1247 OID 9804215)
-- Name: miejsce_zlecenia; Type: TYPE; Schema: public; Owner: rm
--

CREATE TYPE miejsce_zlecenia AS ENUM (
    'zaladunek',
    'rozladunek',
    'odprawa_granica',
    'odprawa_ostateczna'
);


ALTER TYPE miejsce_zlecenia OWNER TO rm;

--
-- TOC entry 676 (class 1247 OID 9804224)
-- Name: status_apk_mobilnej; Type: TYPE; Schema: public; Owner: rm
--

CREATE TYPE status_apk_mobilnej AS ENUM (
    'brak_telefonu',
    'nie_wyslano_sms',
    'wyslano_sms',
    'wylaczony',
    'aktywny'
);


ALTER TYPE status_apk_mobilnej OWNER TO rm;

--
-- TOC entry 758 (class 1247 OID 9804236)
-- Name: typ_wal_faktury; Type: TYPE; Schema: public; Owner: rm
--

CREATE TYPE typ_wal_faktury AS ENUM (
    'PLN',
    'waluta',
    'w-p/wal-PLN',
    'w-p/wal-wal'
);


ALTER TYPE typ_wal_faktury OWNER TO rm;

--
-- TOC entry 761 (class 1247 OID 9804246)
-- Name: typ_zlecenia; Type: TYPE; Schema: public; Owner: rm
--

CREATE TYPE typ_zlecenia AS ENUM (
    'trp',
    'trp_anlw',
    'trp_tmp',
    'prm',
    'prm_anlw',
    'prm_tmp'
);


ALTER TYPE typ_zlecenia OWNER TO rm;

--
-- TOC entry 764 (class 1247 OID 9804261)
-- Name: wlasc_dane; Type: TYPE; Schema: public; Owner: rm
--

CREATE TYPE wlasc_dane AS (
	id integer,
	nazwa text
);


ALTER TYPE wlasc_dane OWNER TO rm;

--
-- TOC entry 360 (class 1255 OID 9804262)
-- Name: czas_ost_wykorz(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION czas_ost_wykorz() RETURNS trigger
    LANGUAGE plpgsql STABLE
    AS '
BEGIN
NEW.czas_ost_wykorz = now();
RETURN NEW;
END;
';


ALTER FUNCTION public.czas_ost_wykorz() OWNER TO rm;

--
-- TOC entry 361 (class 1255 OID 9804263)
-- Name: czas_ost_wykorz_kontrah(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION czas_ost_wykorz_kontrah() RETURNS trigger
    LANGUAGE plpgsql STABLE
    AS '
BEGIN
	IF NEW.vat_weryf_czas = OLD.vat_weryf_czas THEN
		NEW.czas_ost_wykorz = now();
    END IF;
RETURN NEW;
END;
';


ALTER FUNCTION public.czas_ost_wykorz_kontrah() OWNER TO rm;

--
-- TOC entry 362 (class 1255 OID 9804264)
-- Name: czas_utworz(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION czas_utworz() RETURNS trigger
    LANGUAGE plpgsql STABLE
    AS '
BEGIN
IF NEW.czas_utworz IS NULL THEN
	NEW.czas_utworz = now();
END IF;
RETURN NEW;
END;
';


ALTER FUNCTION public.czas_utworz() OWNER TO rm;

--
-- TOC entry 363 (class 1255 OID 9804265)
-- Name: czasy(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION czasy() RETURNS void
    LANGUAGE plpgsql
    AS '
DECLARE
	r public.zlecenie_adres;
    
BEGIN

	FOR r IN 
    	SELECT * FROM public.zlecenie_adres
    LOOP
          UPDATE public.zlecenie_adres
          SET 
          	klient_end_data = klient_start_data,
          	klient_end_godz = klient_start_godz,
          	przew_end_data = przew_start_data,
          	przew_end_godz = przew_start_godz
          WHERE 
          	nr_zlec_naszego = r.nr_zlec_naszego;
    END LOOP;

END
';


ALTER FUNCTION public.czasy() OWNER TO rm;

--
-- TOC entry 364 (class 1255 OID 9804266)
-- Name: daj_nacz_wlasc(text); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION daj_nacz_wlasc(nr_rej text) RETURNS wlasc_dane
    LANGUAGE plpgsql
    AS '
DECLARE wlasciciel wlasc_dane;
BEGIN
  IF EXISTS (SELECT * FROM public.naczepa WHERE nacz_nr_rej = nr_rej) THEN 
      wlasciciel.id := (
      			  	SELECT przewoz_id 
                  	FROM public.naczepa 
                  	WHERE nacz_nr_rej = nr_rej
                  	LIMIT 1);
          
      IF wlasciciel.id IS NOT NULL THEN
       		wlasciciel.nazwa := (
            		SELECT nazwa_skrocona 
                    FROM public.kontrahent 
                    WHERE kontrahent.id = wlasciciel.id);

       END IF;
  END IF;
  RETURN wlasciciel;
END;
';


ALTER FUNCTION public.daj_nacz_wlasc(nr_rej text) OWNER TO rm;

--
-- TOC entry 365 (class 1255 OID 9804267)
-- Name: integer_w_date(integer); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION integer_w_date(x integer) RETURNS date
    LANGUAGE plpgsql IMMUTABLE STRICT
    AS '
BEGIN
SELECT NULL;
END
';


ALTER FUNCTION public.integer_w_date(x integer) OWNER TO rm;

--
-- TOC entry 366 (class 1255 OID 9804268)
-- Name: integer_w_timestamp(integer); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION integer_w_timestamp(x integer) RETURNS timestamp without time zone
    LANGUAGE plpgsql IMMUTABLE STRICT
    AS '
BEGIN
SELECT NULL;
END
';


ALTER FUNCTION public.integer_w_timestamp(x integer) OWNER TO rm;

--
-- TOC entry 367 (class 1255 OID 9804269)
-- Name: klient_waluta(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION klient_waluta() RETURNS void
    LANGUAGE plpgsql
    AS '
DECLARE
	r public.klient;
    
BEGIN

	FOR r IN 
    	SELECT * FROM public.klient
    LOOP
          UPDATE public.klient
          SET 
          	sprzed_waluta = ''PLN''
          WHERE 
          	sprzed_waluta = null;
    END LOOP;

END
';


ALTER FUNCTION public.klient_waluta() OWNER TO rm;

--
-- TOC entry 380 (class 1255 OID 9804270)
-- Name: przepisz_kontakty(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION przepisz_kontakty() RETURNS void
    LANGUAGE plpgsql
    AS '
DECLARE
	r public.sl_kierowca;
    
BEGIN

	FOR r IN 
		(SELECT telefon 
        FROM public.sl_kierowca 
        WHERE NOT telefon IS NULL)
    LOOP
    	IF NOT EXISTS (SELECT * FROM smartloc.telefon_monitorowany 
        	WHERE smartloc.telefon_monitorowany.telefon = r.telefon)
            AND NOT r.telefon IS NULL
            THEN
    
              INSERT INTO smartloc.telefon_monitorowany (telefon)
              VALUES (r.telefon);
        END IF;
    END LOOP;

END
';


ALTER FUNCTION public.przepisz_kontakty() OWNER TO rm;

--
-- TOC entry 381 (class 1255 OID 9804271)
-- Name: sl_kontakt_dodaj(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION sl_kontakt_dodaj() RETURNS trigger
    LANGUAGE plpgsql
    AS '
DECLARE
BEGIN
    IF NOT NEW.kierowca_id IS NULL THEN

      IF NOT EXISTS 
      	(SELECT * FROM smartloc.telefon_monitorowany
        WHERE telefon = NEW.telefon) THEN

          INSERT INTO smartloc.telefon_monitorowany (telefon)
          VALUES (NEW.telefon);
      END IF;

    END IF;
    RETURN NULL;
END;
';


ALTER FUNCTION public.sl_kontakt_dodaj() OWNER TO rm;

--
-- TOC entry 382 (class 1255 OID 9804272)
-- Name: sl_kontakt_usun(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION sl_kontakt_usun() RETURNS trigger
    LANGUAGE plpgsql
    AS '
DECLARE
BEGIN
    DELETE FROM smartloc.telefon_monitorowany
    WHERE smartloc.telefon_monitorowany.telefon = OLD.telefon;
    RETURN NULL;
END;
';


ALTER FUNCTION public.sl_kontakt_usun() OWNER TO rm;

--
-- TOC entry 383 (class 1255 OID 9804273)
-- Name: sl_kontakt_zmiana(); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION sl_kontakt_zmiana() RETURNS trigger
    LANGUAGE plpgsql
    AS '
DECLARE
BEGIN
    IF NOT NEW.telefon = OLD.telefon THEN
    	UPDATE smartloc.telefon_monitorowany
        SET smartloc.telefon_monitorowany.niczyj = false
        WHERE smartloc.telefon_monitorowany.telefon = NEW.telefon;
        
        IF NOT FOUND THEN
            INSERT INTO smartloc.telefon_monitorowany (telefon)
            VALUES (NEW.telefon);
        END IF;
    END IF;
    RETURN NEW;
END;
';


ALTER FUNCTION public.sl_kontakt_zmiana() OWNER TO rm;

--
-- TOC entry 384 (class 1255 OID 9804274)
-- Name: string_to_array(character varying); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION string_to_array(src_txt character varying) RETURNS text[]
    LANGUAGE plpgsql
    AS '
BEGIN
    RETURN ARRAY [
        SUBSTRING(src_txt FROM 1 FOR 250),
        SUBSTRING(src_txt FROM 251 FOR 250),
        SUBSTRING(src_txt FROM 501 FOR 250),
        SUBSTRING(src_txt FROM 751 FOR 250),
        SUBSTRING(src_txt FROM 1001 FOR 250),
        SUBSTRING(src_txt FROM 1251 FOR 250),
        SUBSTRING(src_txt FROM 1501 FOR 250),
        SUBSTRING(src_txt FROM 1751 FOR 250),
        SUBSTRING(src_txt FROM 2001 FOR 250)
    ];
END;
';


ALTER FUNCTION public.string_to_array(src_txt character varying) OWNER TO rm;

--
-- TOC entry 385 (class 1255 OID 9804275)
-- Name: trp_order_date(date, date, date); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION trp_order_date(reg_cust_load_start_date date, reg_date date, adr_date date) RETURNS date
    LANGUAGE plpgsql
    AS '
BEGIN
    -- ALWAYS ONLY pass LOADING DATE HERE in arg: ''reg_cust_load_start_date''
    -- => if it is null then we have old ver.
    -- => if it exists then we have new ver.

    -- old ver.: date is not recorded in DB, so it has to be taken from ord addresses
    IF reg_cust_load_start_date IS NULL THEN 
        RETURN adr_date;
    -- new ver.: order date is in DB, we take it
    ELSE 
        RETURN reg_date;
    END IF;
END;
';


ALTER FUNCTION public.trp_order_date(reg_cust_load_start_date date, reg_date date, adr_date date) OWNER TO rm;

--
-- TOC entry 386 (class 1255 OID 9804276)
-- Name: trp_order_time(date, time without time zone, time without time zone); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION trp_order_time(reg_cust_load_start_date date, reg_time time without time zone, adr_time time without time zone) RETURNS time without time zone
    LANGUAGE plpgsql
    AS '
BEGIN
    -- ALWAYS ONLY pass LOADING DATE HERE in arg: ''reg_cust_load_start_date''
    -- => if it is null then we have old ver.
    -- => if it exists then we have new ver.
    
    -- old ver.: time is not recorded in DB, so it has to be taken from ord addresses
    IF reg_cust_load_start_date IS NULL THEN 
        RETURN adr_time;
    -- new ver.: order time is in DB, we take it
    ELSE 
        RETURN reg_time;
    END IF;
END;
';


ALTER FUNCTION public.trp_order_time(reg_cust_load_start_date date, reg_time time without time zone, adr_time time without time zone) OWNER TO rm;

--
-- TOC entry 387 (class 1255 OID 9804277)
-- Name: zapisz_adres(integer, character varying, integer, character varying, character varying, character varying, character varying, numeric, numeric); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION zapisz_adres(adres_id integer, a_nazwa_firmy character varying, a_id_miasto_kod1 integer, a_kod_2 character varying, a_ulica character varying, a_nr_domu character varying, a_nr_lokalu character varying, a_x numeric, a_y numeric) RETURNS integer
    LANGUAGE plpgsql
    AS '
BEGIN
--	IF adres_id IS NULL THEN

--    	adres_id = (SELECT id FROM public.adres
--                    WHERE adres.nazwa_firmy_pelna = a_nazwa_firmy
--                    AND adres.id_miasto_kod1 = a_id_miasto_kod1
--                    AND adres.kod_2 = a_kod_2
--                    AND adres.ulica = a_ulica
--                    AND adres.nr_domu = a_nr_domu
--                    AND adres.nr_lokalu = a_nr_lokalu);

--        IF adres_id IS NULL THEN

--            adres_id = (SELECT id FROM public.adres
--                        WHERE adres.nazwa_firmy_pelna = a_nazwa_firmy
--                        AND adres.id_miasto_kod1 = a_id_miasto_kod1
--                        AND adres.kod_2 = a_kod_2
--                        AND adres.ulica = a_ulica
--                        AND adres.nr_domu = a_nr_domu);
--        END IF;
--    END IF;



    IF adres_id IS NULL THEN 
               
        INSERT INTO public.adres 
            (nazwa_firmy_pelna, id_miasto_kod1, kod_2, 
            ulica, nr_domu, nr_lokalu, x, y) 
        VALUES 
            (a_nazwa_firmy, a_id_miasto_kod1, a_kod_2, 
            a_ulica, a_nr_domu, a_nr_lokalu, a_x, a_y);
                    
        adres_id = (SELECT CURRVAL (''adres_id_seq''));
        
    ELSE
    	UPDATE public.adres
        SET 
        	nazwa_firmy_pelna = a_nazwa_firmy, 
            id_miasto_kod1 = a_id_miasto_kod1, 
            kod_2 = a_kod_2, 
            ulica = a_ulica, 
            nr_domu = a_nr_domu, 
            nr_lokalu = a_nr_lokalu, 
            x = a_x, 
            y = a_y 
        WHERE adres.id = adres_id;
    
    END IF;

    RETURN adres_id;
END;
';


ALTER FUNCTION public.zapisz_adres(adres_id integer, a_nazwa_firmy character varying, a_id_miasto_kod1 integer, a_kod_2 character varying, a_ulica character varying, a_nr_domu character varying, a_nr_lokalu character varying, a_x numeric, a_y numeric) OWNER TO rm;

--
-- TOC entry 388 (class 1255 OID 9804278)
-- Name: zapisz_miasto(integer, character varying); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION zapisz_miasto(miasto_id integer, miasto_nazwa character varying) RETURNS integer
    LANGUAGE plpgsql
    AS '
BEGIN
	IF miasto_id IS NULL THEN
		INSERT INTO public.miasto (nazwa) VALUES (miasto_nazwa);
        miasto_id = (SELECT CURRVAL (''miasto_id_seq''));
        
    ELSE
    	UPDATE public.miasto
        SET nazwa = miasto_nazwa 
        WHERE miasto.id = miasto_id;
    
    END IF;

    RETURN miasto_id;
END;
';


ALTER FUNCTION public.zapisz_miasto(miasto_id integer, miasto_nazwa character varying) OWNER TO rm;

--
-- TOC entry 389 (class 1255 OID 9804279)
-- Name: zapisz_miasto_kod(integer, character varying); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION zapisz_miasto_kod(mk_miasto_id integer, mk_kod_1 character varying) RETURNS integer
    LANGUAGE plpgsql
    AS '
DECLARE 
	miasto_kod_id INTEGER;

BEGIN
    miasto_kod_id = (SELECT id FROM public.miasto_kod_poczt_1
                    WHERE miasto_kod_poczt_1.miasto_id = mk_miasto_id
                    AND miasto_kod_poczt_1.kod_poczt_1_id = mk_kod_1);

	IF miasto_kod_id IS NULL THEN
		INSERT INTO public.miasto_kod_poczt_1 (miasto_id, kod_poczt_1_id)
        VALUES (mk_miasto_id, mk_kod_1);
        miasto_kod_id = (SELECT CURRVAL (''miasto_kod_pocztowy1_id_seq''));
    
    END IF;

    RETURN miasto_kod_id;
END;
';


ALTER FUNCTION public.zapisz_miasto_kod(mk_miasto_id integer, mk_kod_1 character varying) OWNER TO rm;

--
-- TOC entry 390 (class 1255 OID 9804280)
-- Name: zapisz_nazwe_miasta(character varying); Type: FUNCTION; Schema: public; Owner: rm
--

CREATE FUNCTION zapisz_nazwe_miasta(miasto_nazwa character varying) RETURNS integer
    LANGUAGE plpgsql
    AS '
DECLARE 
    miasto_id INTEGER;

BEGIN
    miasto_id = (SELECT id FROM public.miasto
                       WHERE miasto.nazwa = miasto_nazwa
                       LIMIT 1);

    IF miasto_id IS NULL THEN
        INSERT INTO public.miasto (nazwa) VALUES (miasto_nazwa);
            miasto_id = (SELECT CURRVAL (''miasto_id_seq''));
    END IF;

    RETURN miasto_id;
END;
';


ALTER FUNCTION public.zapisz_nazwe_miasta(miasto_nazwa character varying) OWNER TO rm;

SET search_path = smartloc, pg_catalog;

--
-- TOC entry 391 (class 1255 OID 9804281)
-- Name: popraw_pozycje(); Type: FUNCTION; Schema: smartloc; Owner: rm
--

CREATE FUNCTION popraw_pozycje() RETURNS void
    LANGUAGE plpgsql
    AS '
DECLARE	
	r smartloc.pozycja;
    
BEGIN

	FOR r IN 
    	SELECT * FROM smartloc.pozycja
    LOOP
	    IF	r.x > r.y THEN
          UPDATE smartloc.pozycja
          SET 
          	x = r.y,
          	y = r.x
          WHERE 
          	id = r.id;
        END IF;
    END LOOP;
    
    DROP TABLE smartloc.tmp;

END;
';


ALTER FUNCTION smartloc.popraw_pozycje() OWNER TO rm;

--
-- TOC entry 392 (class 1255 OID 9804282)
-- Name: zapisz_pozycje(integer, numeric, numeric, integer); Type: FUNCTION; Schema: smartloc; Owner: rm
--

CREATE FUNCTION zapisz_pozycje(p_samochod_id integer, p_x numeric, p_y numeric, p_c integer) RETURNS integer
    LANGUAGE plpgsql
    AS '
DECLARE 
	pozycja_id INTEGER;

BEGIN
    pozycja_id = (SELECT id FROM smartloc.pozycja
    				WHERE samochod_id = p_samochod_id
    				AND c = p_c);

	IF pozycja_id IS NULL THEN
		INSERT INTO smartloc.pozycja (samochod_id, x, y, c)
        VALUES (p_samochod_id, p_x, p_y, p_c);
        pozycja_id = (SELECT CURRVAL (''smartloc.pozycja_id_seq''));
    
    END IF;

    RETURN pozycja_id;
END;
';


ALTER FUNCTION smartloc.zapisz_pozycje(p_samochod_id integer, p_x numeric, p_y numeric, p_c integer) OWNER TO rm;

SET search_path = public, pg_catalog;

SET default_tablespace = '';

-- SET default_with_oids = false;

--
-- TOC entry 187 (class 1259 OID 9804283)
-- Name: adr; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE adr (
    id integer DEFAULT nextval(('public.adr_id_seq'::text)::regclass) NOT NULL,
    poz_porz integer NOT NULL,
    adr_nazw character varying(16) NOT NULL,
    adr_opis character varying(100) NOT NULL
);


ALTER TABLE adr OWNER TO rm;

--
-- TOC entry 188 (class 1259 OID 9804287)
-- Name: adres_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE adres_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE adres_id_seq OWNER TO rm;

--
-- TOC entry 189 (class 1259 OID 9804289)
-- Name: adres; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE adres (
    id integer DEFAULT nextval('adres_id_seq'::regclass) NOT NULL,
    nazwa_firmy_pelna character varying DEFAULT '(podaj nazwe firmy pod tym adresem)'::character varying NOT NULL,
    id_miasto_kod1 integer,
    kod_2 character varying,
    ulica character varying,
    nr_domu character varying,
    nr_lokalu character varying,
    x numeric(9,6),
    y numeric(9,6)
);
ALTER TABLE ONLY adres ALTER COLUMN id SET STATISTICS 0;


ALTER TABLE adres OWNER TO rm;

--
-- TOC entry 3264 (class 0 OID 0)
-- Dependencies: 189
-- Name: TABLE adres; Type: COMMENT; Schema: public; Owner: rm
--

COMMENT ON TABLE adres IS 'Adres pocztowy z nazwÄ… podmiotu pod tym adresem.';


--
-- TOC entry 190 (class 1259 OID 9804297)
-- Name: klient; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE klient (
    id integer NOT NULL,
    klient_priorytet smallint DEFAULT 2 NOT NULL,
    klient_kj integer,
    ochrona boolean DEFAULT false NOT NULL,
    uwagi text,
    tabor_wym character varying,
    kontr_aut_zmin1 boolean DEFAULT false NOT NULL,
    kontr_aut_z0 boolean DEFAULT false NOT NULL,
    kontr_aut_zplu1 boolean DEFAULT false NOT NULL,
    kontr_aut_rmin1 boolean DEFAULT false NOT NULL,
    kontr_aut_r0 boolean DEFAULT false NOT NULL,
    kontr_aut_rplu1 boolean DEFAULT false NOT NULL,
    klient_pl_zagr character varying NOT NULL,
    sprzed_waluta character varying,
    sprzed_typ_walut character varying,
    plat_term_typ character varying,
    plat_term_dni integer,
    aktywny boolean DEFAULT true NOT NULL,
    wymaga_kierowce boolean DEFAULT false NOT NULL,
    wymaga_nr_rej boolean DEFAULT false NOT NULL,
    nasz_bank_pln character varying DEFAULT 'Citi'::character varying NOT NULL,
    nasz_bank_eur character varying DEFAULT 'Citi'::character varying NOT NULL,
    nasz_bank_gbp character varying DEFAULT 'Citi'::character varying NOT NULL,
    nasz_bank_sek character varying DEFAULT 'Citi'::character varying NOT NULL,
    term_zal_wymagany smallint DEFAULT 0 NOT NULL,
    term_rozl_wymagany smallint DEFAULT 0 NOT NULL,
    max_spozn_metryki integer DEFAULT 0 NOT NULL,
    data_wal_transp character varying NOT NULL,
    data_wal_zwyk character varying NOT NULL
);


ALTER TABLE klient OWNER TO rm;

--
-- TOC entry 191 (class 1259 OID 9804321)
-- Name: kod_poczt_1; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE kod_poczt_1 (
    id character varying NOT NULL,
    kraj_id character varying NOT NULL,
    kp1_kod character varying NOT NULL
);


ALTER TABLE kod_poczt_1 OWNER TO rm;

--
-- TOC entry 192 (class 1259 OID 9804327)
-- Name: kontrahent_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE kontrahent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE kontrahent_id_seq OWNER TO rm;

--
-- TOC entry 193 (class 1259 OID 9804329)
-- Name: kontrahent; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE kontrahent (
    id integer DEFAULT nextval('kontrahent_id_seq'::regclass) NOT NULL,
    skasowany boolean DEFAULT false NOT NULL,
    czas_utworz date,
    czas_ost_wykorz timestamp without time zone DEFAULT now() NOT NULL,
    nazwa_skrocona character varying NOT NULL,
    jezyk character varying,
    rynki text,
    uwagi character varying,
    nr_rejestrowy_typ character varying,
    nr_rejestrowy character varying,
    vat_nr character varying,
    vat_aktual boolean DEFAULT true NOT NULL,
    vat_weryf_czas timestamp without time zone DEFAULT '-infinity'::date NOT NULL,
    symf_nazwa character varying,
    symf_konto_rozrach character varying,
    nazwa_lim character varying,
    id_adres_siedz integer,
    id_adres_krsp integer
);


ALTER TABLE kontrahent OWNER TO rm;

--
-- TOC entry 194 (class 1259 OID 9804340)
-- Name: kraj; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE kraj (
    id character varying NOT NULL,
    nazwa character varying NOT NULL,
    kraj_id character varying NOT NULL,
    vat_nr_format character varying
);


ALTER TABLE kraj OWNER TO rm;

--
-- TOC entry 3265 (class 0 OID 0)
-- Dependencies: 194
-- Name: COLUMN kraj.vat_nr_format; Type: COMMENT; Schema: public; Owner: rm
--

COMMENT ON COLUMN kraj.vat_nr_format IS 'Format numeru VAT - jeĹ›li go znamy dla tego kraju';


--
-- TOC entry 195 (class 1259 OID 9804346)
-- Name: miasto_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE miasto_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE miasto_id_seq OWNER TO rm;

--
-- TOC entry 196 (class 1259 OID 9804348)
-- Name: miasto; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE miasto (
    id integer DEFAULT nextval('miasto_id_seq'::regclass) NOT NULL,
    nazwa character varying NOT NULL
);


ALTER TABLE miasto OWNER TO rm;

--
-- TOC entry 197 (class 1259 OID 9804355)
-- Name: miasto_kod_poczt_1; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE miasto_kod_poczt_1 (
    miasto_id integer NOT NULL,
    kod_poczt_1_id character varying NOT NULL,
    id integer NOT NULL
);


ALTER TABLE miasto_kod_poczt_1 OWNER TO rm;

--
-- TOC entry 198 (class 1259 OID 9804361)
-- Name: przewoznik; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE przewoznik (
    id integer NOT NULL,
    kj_stala integer DEFAULT 2 NOT NULL,
    grozny boolean,
    uwagi text,
    tabor_pos character varying,
    kj_tymcz smallint,
    kj_tymcz_term date,
    aktywny boolean DEFAULT true NOT NULL
);


ALTER TABLE przewoznik OWNER TO rm;

--
-- TOC entry 199 (class 1259 OID 9804369)
-- Name: kontrahent_adres_siedz; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW kontrahent_adres_siedz AS
 SELECT kontrahent.id AS kontrah_id,
    adres.id AS adres_id,
    miasto.id AS miasto_id,
    kod_poczt_1.kraj_id,
    kraj.nazwa AS kraj_nazwa,
    kontrahent.vat_nr,
    ( SELECT (EXISTS ( SELECT klient.id,
                    klient.klient_priorytet,
                    klient.klient_kj,
                    klient.ochrona,
                    klient.uwagi,
                    klient.tabor_wym,
                    klient.kontr_aut_zmin1,
                    klient.kontr_aut_z0,
                    klient.kontr_aut_zplu1,
                    klient.kontr_aut_rmin1,
                    klient.kontr_aut_r0,
                    klient.kontr_aut_rplu1,
                    klient.klient_pl_zagr,
                    klient.sprzed_waluta,
                    klient.sprzed_typ_walut,
                    klient.plat_term_typ,
                    klient.plat_term_dni,
                    klient.aktywny,
                    klient.wymaga_kierowce,
                    klient.wymaga_nr_rej,
                    klient.nasz_bank_pln,
                    klient.nasz_bank_eur,
                    klient.nasz_bank_gbp,
                    klient.nasz_bank_sek,
                    klient.term_zal_wymagany,
                    klient.term_rozl_wymagany,
                    klient.max_spozn_metryki,
                    klient.data_wal_transp,
                    klient.data_wal_zwyk
                   FROM klient
                  WHERE (kontrahent.id = klient.id))) AS "exists") AS kli,
    ( SELECT (EXISTS ( SELECT przewoznik.id,
                    przewoznik.kj_stala,
                    przewoznik.grozny,
                    przewoznik.uwagi,
                    przewoznik.tabor_pos,
                    przewoznik.kj_tymcz,
                    przewoznik.kj_tymcz_term,
                    przewoznik.aktywny
                   FROM przewoznik
                  WHERE (kontrahent.id = przewoznik.id))) AS "exists") AS przew,
    kontrahent.nazwa_skrocona,
    adres.nazwa_firmy_pelna AS nazwa_firmy,
    miasto_kod_poczt_1.kod_poczt_1_id AS kod_1,
    adres.kod_2,
    miasto.nazwa AS miasto,
    adres.ulica,
    adres.nr_domu,
    adres.nr_lokalu,
    adres.x,
    adres.y
   FROM (((((kontrahent
     JOIN adres ON ((kontrahent.id_adres_siedz = adres.id)))
     LEFT JOIN miasto_kod_poczt_1 ON ((miasto_kod_poczt_1.id = adres.id_miasto_kod1)))
     LEFT JOIN miasto ON ((miasto.id = miasto_kod_poczt_1.miasto_id)))
     LEFT JOIN kod_poczt_1 ON (((kod_poczt_1.id)::text = (miasto_kod_poczt_1.kod_poczt_1_id)::text)))
     LEFT JOIN kraj ON (((kraj.id)::text = (kod_poczt_1.kraj_id)::text)));


ALTER TABLE kontrahent_adres_siedz OWNER TO rm;

--
-- TOC entry 200 (class 1259 OID 9804374)
-- Name: miejsce_zal_rozl_id_miejsce_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE miejsce_zal_rozl_id_miejsce_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE miejsce_zal_rozl_id_miejsce_seq OWNER TO rm;

--
-- TOC entry 201 (class 1259 OID 9804376)
-- Name: miejsce_zal_rozl; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE miejsce_zal_rozl (
    id_miejsce integer DEFAULT nextval('miejsce_zal_rozl_id_miejsce_seq'::regclass) NOT NULL,
    id_kontrah integer NOT NULL,
    id_klient integer NOT NULL,
    miejsce_zlecenia smallint NOT NULL,
    uwagi character varying
);


ALTER TABLE miejsce_zal_rozl OWNER TO rm;

--
-- TOC entry 202 (class 1259 OID 9804383)
-- Name: zlec_adresy; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlec_adresy (
    id integer NOT NULL,
    id_zlec integer,
    zal_rozl character varying NOT NULL,
    kolejnosc_dojazdu integer NOT NULL,
    zrealizowane boolean DEFAULT false,
    miejsce_zal_rozl_id integer NOT NULL,
    klient_start_data date,
    klient_start_godz time without time zone,
    klient_end_data date,
    klient_end_godz time without time zone,
    przew_start_data date,
    przew_start_godz time without time zone,
    przew_end_data date,
    przew_end_godz time without time zone,
    uwagi character varying
);


ALTER TABLE zlec_adresy OWNER TO rm;

--
-- TOC entry 203 (class 1259 OID 9804390)
-- Name: zlecenie_trp; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlecenie_trp (
    id_zlec integer DEFAULT nextval(('public.zlecenie_trp_id_seq'::text)::regclass) NOT NULL,
    nr_zlec_naszego integer NOT NULL,
    druk smallint,
    druk_przed_anl smallint,
    ladunek character varying,
    typ_nacz character varying,
    nr_referencyjny character varying,
    nr_korekty smallint,
    spec character varying,
    rynek character varying,
    ladunek_wart numeric,
    kier_id integer,
    wlasc_samoch character varying,
    odpr_granica character varying,
    granica_przejs character varying,
    odpr_ostat character varying,
    prom_cena numeric,
    prom_wal character varying,
    metr_zal_start_data date,
    metr_zal_start_godz time without time zone,
    metr_zal_end_data date,
    metr_zal_end_godz time without time zone,
    metr_zal_spozn character varying,
    metr_rozl_start_data date,
    metr_rozl_start_godz time without time zone,
    metr_rozl_end_data date,
    metr_rozl_end_godz time without time zone,
    metr_rozl_spozn character varying,
    metr_uch_przew character varying,
    metr_uch_przew_opis character varying,
    metr_uch_kli character varying,
    metr_okoliczn character varying,
    sggl character varying,
    rej_zal_kod character varying,
    rej_zal_adr character varying,
    rej_zal_kli_start_data date,
    rej_zal_kli_start_godz time without time zone,
    rej_zal_kli_end_data date,
    rej_zal_kli_end_godz time without time zone,
    rej_zal_przew_start_data date,
    rej_zal_przew_start_godz time without time zone,
    rej_zal_przew_end_data date,
    rej_zal_przew_end_godz time without time zone,
    rej_rozl_kod character varying,
    rej_rozl_adr character varying,
    rej_rozl_kli_start_data date,
    rej_rozl_kli_start_godz time without time zone,
    rej_rozl_kli_end_data date,
    rej_rozl_kli_end_godz time without time zone,
    rej_rozl_przew_start_data date,
    rej_rozl_przew_start_godz time without time zone,
    rej_rozl_przew_end_data date,
    rej_rozl_przew_end_godz time without time zone,
    czas_ost_przew_zmian timestamp without time zone,
    czas_ost_przew_druk timestamp without time zone,
    czas_ost_kli_zmian timestamp without time zone,
    czas_ost_kli_druk timestamp without time zone
);


ALTER TABLE zlecenie_trp OWNER TO rm;

--
-- TOC entry 204 (class 1259 OID 9804397)
-- Name: adr_all_rozladunek; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW adr_all_rozladunek AS
 SELECT zlecenie_trp.nr_zlec_naszego,
    adr.kolejnosc_dojazdu,
    adr.zrealizowane,
    adr.klient_start_data,
    adr.klient_start_godz,
    adr.klient_end_data,
    adr.klient_end_godz,
    adr.przew_start_data,
    adr.przew_start_godz,
    adr.przew_end_data,
    adr.przew_end_godz,
    kontrahent_adres_siedz.nazwa_firmy,
    kontrahent_adres_siedz.kod_1,
    kontrahent_adres_siedz.kod_2,
    kontrahent_adres_siedz.miasto,
    kontrahent_adres_siedz.ulica,
    kontrahent_adres_siedz.nr_domu,
    kontrahent_adres_siedz.nr_lokalu,
    miejsce_zal_rozl.uwagi
   FROM (((( SELECT zlec_adresy.id_zlec,
            zlec_adresy.kolejnosc_dojazdu,
            zlec_adresy.zrealizowane,
            zlec_adresy.klient_start_data,
            zlec_adresy.klient_start_godz,
            zlec_adresy.klient_end_data,
            zlec_adresy.klient_end_godz,
            zlec_adresy.przew_start_data,
            zlec_adresy.przew_start_godz,
            zlec_adresy.przew_end_data,
            zlec_adresy.przew_end_godz,
            zlec_adresy.miejsce_zal_rozl_id
           FROM zlec_adresy
          WHERE ((zlec_adresy.zal_rozl)::text = 'rozladunek'::text)) adr
     LEFT JOIN zlecenie_trp ON ((zlecenie_trp.id_zlec = adr.id_zlec)))
     LEFT JOIN miejsce_zal_rozl ON ((miejsce_zal_rozl.id_miejsce = adr.miejsce_zal_rozl_id)))
     LEFT JOIN kontrahent_adres_siedz ON ((miejsce_zal_rozl.id_kontrah = kontrahent_adres_siedz.kontrah_id)));


ALTER TABLE adr_all_rozladunek OWNER TO rm;

--
-- TOC entry 205 (class 1259 OID 9804402)
-- Name: adr_all_zaladunek; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW adr_all_zaladunek AS
 SELECT zlecenie_trp.nr_zlec_naszego,
    adr.kolejnosc_dojazdu,
    adr.zrealizowane,
    adr.klient_start_data,
    adr.klient_start_godz,
    adr.klient_end_data,
    adr.klient_end_godz,
    adr.przew_start_data,
    adr.przew_start_godz,
    adr.przew_end_data,
    adr.przew_end_godz,
    kontrahent_adres_siedz.nazwa_firmy,
    kontrahent_adres_siedz.kod_1,
    kontrahent_adres_siedz.kod_2,
    kontrahent_adres_siedz.miasto,
    kontrahent_adres_siedz.ulica,
    kontrahent_adres_siedz.nr_domu,
    kontrahent_adres_siedz.nr_lokalu,
    miejsce_zal_rozl.uwagi
   FROM (((( SELECT zlec_adresy.id_zlec,
            zlec_adresy.kolejnosc_dojazdu,
            zlec_adresy.zrealizowane,
            zlec_adresy.klient_start_data,
            zlec_adresy.klient_start_godz,
            zlec_adresy.klient_end_data,
            zlec_adresy.klient_end_godz,
            zlec_adresy.przew_start_data,
            zlec_adresy.przew_start_godz,
            zlec_adresy.przew_end_data,
            zlec_adresy.przew_end_godz,
            zlec_adresy.miejsce_zal_rozl_id
           FROM zlec_adresy
          WHERE ((zlec_adresy.zal_rozl)::text = 'zaladunek'::text)) adr
     LEFT JOIN zlecenie_trp ON ((zlecenie_trp.id_zlec = adr.id_zlec)))
     LEFT JOIN miejsce_zal_rozl ON ((miejsce_zal_rozl.id_miejsce = adr.miejsce_zal_rozl_id)))
     LEFT JOIN kontrahent_adres_siedz ON ((miejsce_zal_rozl.id_kontrah = kontrahent_adres_siedz.kontrah_id)));


ALTER TABLE adr_all_zaladunek OWNER TO rm;

--
-- TOC entry 206 (class 1259 OID 9804407)
-- Name: adr_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE adr_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE adr_id_seq OWNER TO rm;

--
-- TOC entry 207 (class 1259 OID 9804409)
-- Name: adr_naczepa; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE adr_naczepa (
    nacz_nr_rej character varying(16) NOT NULL,
    adr_id integer NOT NULL
);


ALTER TABLE adr_naczepa OWNER TO rm;

--
-- TOC entry 208 (class 1259 OID 9804412)
-- Name: adr_rozladunek; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW adr_rozladunek AS
 SELECT adr_all_rozladunek.nr_zlec_naszego,
    adr_all_rozladunek.kolejnosc_dojazdu,
    adr_all_rozladunek.zrealizowane,
    adr_all_rozladunek.klient_start_data,
    adr_all_rozladunek.klient_start_godz,
    adr_all_rozladunek.klient_end_data,
    adr_all_rozladunek.klient_end_godz,
    adr_all_rozladunek.przew_start_data,
    adr_all_rozladunek.przew_start_godz,
    adr_all_rozladunek.przew_end_data,
    adr_all_rozladunek.przew_end_godz,
    adr_all_rozladunek.nazwa_firmy,
    adr_all_rozladunek.kod_1,
    adr_all_rozladunek.miasto
   FROM adr_all_rozladunek
  WHERE (adr_all_rozladunek.kolejnosc_dojazdu = 1);


ALTER TABLE adr_rozladunek OWNER TO rm;

--
-- TOC entry 209 (class 1259 OID 9804416)
-- Name: adr_zaladunek; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW adr_zaladunek AS
 SELECT adr_all_zaladunek.nr_zlec_naszego,
    adr_all_zaladunek.kolejnosc_dojazdu,
    adr_all_zaladunek.zrealizowane,
    adr_all_zaladunek.klient_start_data,
    adr_all_zaladunek.klient_start_godz,
    adr_all_zaladunek.klient_end_data,
    adr_all_zaladunek.klient_end_godz,
    adr_all_zaladunek.przew_start_data,
    adr_all_zaladunek.przew_start_godz,
    adr_all_zaladunek.przew_end_data,
    adr_all_zaladunek.przew_end_godz,
    adr_all_zaladunek.nazwa_firmy,
    adr_all_zaladunek.kod_1,
    adr_all_zaladunek.miasto
   FROM adr_all_zaladunek
  WHERE (adr_all_zaladunek.kolejnosc_dojazdu = 1);


ALTER TABLE adr_zaladunek OWNER TO rm;

--
-- TOC entry 210 (class 1259 OID 9804420)
-- Name: klient_limit_staly; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE klient_limit_staly (
    id smallint NOT NULL,
    kontrah_id integer NOT NULL,
    autor_id integer NOT NULL,
    czas_akcept timestamp without time zone,
    kwota integer NOT NULL,
    termin date NOT NULL
);


ALTER TABLE klient_limit_staly OWNER TO rm;

--
-- TOC entry 211 (class 1259 OID 9804423)
-- Name: akcept_limit_staly_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE akcept_limit_staly_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE akcept_limit_staly_id_seq OWNER TO rm;

--
-- TOC entry 3268 (class 0 OID 0)
-- Dependencies: 211
-- Name: akcept_limit_staly_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE akcept_limit_staly_id_seq OWNED BY klient_limit_staly.id;


--
-- TOC entry 212 (class 1259 OID 9804425)
-- Name: akcept_limit_staly_kontrah_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE akcept_limit_staly_kontrah_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE akcept_limit_staly_kontrah_id_seq OWNER TO rm;

--
-- TOC entry 3269 (class 0 OID 0)
-- Dependencies: 212
-- Name: akcept_limit_staly_kontrah_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE akcept_limit_staly_kontrah_id_seq OWNED BY klient_limit_staly.kontrah_id;


--
-- TOC entry 213 (class 1259 OID 9804427)
-- Name: klient_limit_tymcz; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE klient_limit_tymcz (
    id smallint NOT NULL,
    kontrah_id integer NOT NULL,
    autor_id integer NOT NULL,
    czas_akcept timestamp without time zone,
    kwota integer NOT NULL,
    termin date NOT NULL
);


ALTER TABLE klient_limit_tymcz OWNER TO rm;

--
-- TOC entry 214 (class 1259 OID 9804430)
-- Name: akcept_limit_tymcz_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE akcept_limit_tymcz_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE akcept_limit_tymcz_id_seq OWNER TO rm;

--
-- TOC entry 3270 (class 0 OID 0)
-- Dependencies: 214
-- Name: akcept_limit_tymcz_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE akcept_limit_tymcz_id_seq OWNED BY klient_limit_tymcz.id;


--
-- TOC entry 215 (class 1259 OID 9804432)
-- Name: akcept_limit_tymcz_kontrah_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE akcept_limit_tymcz_kontrah_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE akcept_limit_tymcz_kontrah_id_seq OWNER TO rm;

--
-- TOC entry 3271 (class 0 OID 0)
-- Dependencies: 215
-- Name: akcept_limit_tymcz_kontrah_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE akcept_limit_tymcz_kontrah_id_seq OWNED BY klient_limit_tymcz.kontrah_id;


-- SET default_with_oids = true;

--
-- TOC entry 216 (class 1259 OID 9804434)
-- Name: blokada; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE blokada (
    tablica character varying NOT NULL,
    klucz_rek character varying NOT NULL,
    procpid integer NOT NULL,
    backend_start timestamp without time zone NOT NULL
);


ALTER TABLE blokada OWNER TO rm;

-- SET default_with_oids = false;

--
-- TOC entry 217 (class 1259 OID 9804440)
-- Name: blokada_excel; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE blokada_excel (
    plik character varying NOT NULL,
    uzytkownik character varying NOT NULL,
    czas_otwarcia timestamp without time zone NOT NULL
);


ALTER TABLE blokada_excel OWNER TO rm;

--
-- TOC entry 218 (class 1259 OID 9804446)
-- Name: combo_slowniki; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE combo_slowniki (
    combo character varying NOT NULL,
    poz_porz smallint NOT NULL,
    item_id integer DEFAULT nextval(('public.combo_slowniki_item_id_seq'::text)::regclass) NOT NULL,
    item_tekst character varying NOT NULL
);


ALTER TABLE combo_slowniki OWNER TO rm;

--
-- TOC entry 219 (class 1259 OID 9804453)
-- Name: combo_slowniki_item_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE combo_slowniki_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE combo_slowniki_item_id_seq OWNER TO rm;

--
-- TOC entry 220 (class 1259 OID 9804455)
-- Name: dostawca; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE dostawca (
    id integer NOT NULL,
    nazwa_przel character varying(30),
    konto_pln character varying,
    konto_eur character varying,
    konto_gbp character varying,
    konto_sek character varying,
    konto_usd character varying,
    bank_bic character varying,
    bank_syst_przek character varying,
    bank_nazwa character varying,
    koszt_typ_walut character varying,
    koszt_wal_pln character varying NOT NULL,
    dostawca_priorytet smallint DEFAULT 2 NOT NULL
);


ALTER TABLE dostawca OWNER TO rm;

--
-- TOC entry 221 (class 1259 OID 9804462)
-- Name: dostawca_biala_lista; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE dostawca_biala_lista (
    id smallint NOT NULL,
    kontrah_id integer NOT NULL,
    autor_id integer NOT NULL,
    czas_akcept timestamp without time zone,
    wymagana boolean NOT NULL
);


ALTER TABLE dostawca_biala_lista OWNER TO rm;

--
-- TOC entry 222 (class 1259 OID 9804465)
-- Name: dostawca_biala_lista_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE dostawca_biala_lista_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dostawca_biala_lista_id_seq OWNER TO rm;

--
-- TOC entry 3272 (class 0 OID 0)
-- Dependencies: 222
-- Name: dostawca_biala_lista_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE dostawca_biala_lista_id_seq OWNED BY dostawca_biala_lista.id;


--
-- TOC entry 223 (class 1259 OID 9804467)
-- Name: dostawca_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE dostawca_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE dostawca_id_seq OWNER TO rm;

--
-- TOC entry 224 (class 1259 OID 9804469)
-- Name: duble; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE duble (
    id integer
);


ALTER TABLE duble OWNER TO rm;

--
-- TOC entry 225 (class 1259 OID 9804472)
-- Name: email_adres; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE email_adres (
    id integer NOT NULL,
    kontrah_id integer NOT NULL,
    email character varying NOT NULL,
    sort_rodo integer NOT NULL,
    sort_zlec_przew integer NOT NULL,
    sort_zlec_kli integer NOT NULL
);


ALTER TABLE email_adres OWNER TO rm;

--
-- TOC entry 226 (class 1259 OID 9804478)
-- Name: email_adres_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE email_adres_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE email_adres_id_seq OWNER TO rm;

--
-- TOC entry 3273 (class 0 OID 0)
-- Dependencies: 226
-- Name: email_adres_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE email_adres_id_seq OWNED BY email_adres.id;


--
-- TOC entry 227 (class 1259 OID 9804480)
-- Name: email_grupa; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE email_grupa (
    id integer NOT NULL,
    id_element integer NOT NULL
);


ALTER TABLE email_grupa OWNER TO rm;

--
-- TOC entry 228 (class 1259 OID 9804483)
-- Name: email_wysl; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE email_wysl (
    id integer NOT NULL,
    czas_wysl timestamp without time zone NOT NULL,
    nadawca_mail character varying NOT NULL,
    odbiorca_mail character varying NOT NULL,
    mail_folder character varying NOT NULL
);


ALTER TABLE email_wysl OWNER TO rm;

--
-- TOC entry 229 (class 1259 OID 9804489)
-- Name: email_wysl_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE email_wysl_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE email_wysl_id_seq OWNER TO rm;

--
-- TOC entry 3274 (class 0 OID 0)
-- Dependencies: 229
-- Name: email_wysl_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE email_wysl_id_seq OWNED BY email_wysl.id;


--
-- TOC entry 230 (class 1259 OID 9804491)
-- Name: email_wysl_zlec; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE email_wysl_zlec (
    id integer NOT NULL,
    email_id integer NOT NULL,
    zlec_id integer NOT NULL,
    typ integer NOT NULL
);


ALTER TABLE email_wysl_zlec OWNER TO rm;

--
-- TOC entry 231 (class 1259 OID 9804494)
-- Name: email_wysl_zlec_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE email_wysl_zlec_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE email_wysl_zlec_id_seq OWNER TO rm;

--
-- TOC entry 3275 (class 0 OID 0)
-- Dependencies: 231
-- Name: email_wysl_zlec_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE email_wysl_zlec_id_seq OWNED BY email_wysl_zlec.id;


--
-- TOC entry 232 (class 1259 OID 9804496)
-- Name: enm_email_typ; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_email_typ (
    id integer NOT NULL,
    status character varying
);


ALTER TABLE enm_email_typ OWNER TO rm;

--
-- TOC entry 233 (class 1259 OID 9804502)
-- Name: enm_email_typ_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE enm_email_typ_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE enm_email_typ_id_seq OWNER TO rm;

--
-- TOC entry 3276 (class 0 OID 0)
-- Dependencies: 233
-- Name: enm_email_typ_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE enm_email_typ_id_seq OWNED BY enm_email_typ.id;


--
-- TOC entry 234 (class 1259 OID 9804504)
-- Name: enm_jezyk; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_jezyk (
    id smallint NOT NULL,
    skrot character varying NOT NULL
);


ALTER TABLE enm_jezyk OWNER TO rm;

--
-- TOC entry 235 (class 1259 OID 9804510)
-- Name: enm_miejsce_zlecenia; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_miejsce_zlecenia (
    id smallint NOT NULL,
    nazwa character varying
);


ALTER TABLE enm_miejsce_zlecenia OWNER TO rm;

--
-- TOC entry 236 (class 1259 OID 9804516)
-- Name: enm_miejsce_zlecenia_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE enm_miejsce_zlecenia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE enm_miejsce_zlecenia_id_seq OWNER TO rm;

--
-- TOC entry 3278 (class 0 OID 0)
-- Dependencies: 236
-- Name: enm_miejsce_zlecenia_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE enm_miejsce_zlecenia_id_seq OWNED BY enm_miejsce_zlecenia.id;


--
-- TOC entry 237 (class 1259 OID 9804518)
-- Name: enm_nasz_bank_konto; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_nasz_bank_konto (
    id smallint NOT NULL,
    nazwa character varying
);


ALTER TABLE enm_nasz_bank_konto OWNER TO rm;

--
-- TOC entry 238 (class 1259 OID 9804524)
-- Name: enm_nasz_bank_konto_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE enm_nasz_bank_konto_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE enm_nasz_bank_konto_id_seq OWNER TO rm;

--
-- TOC entry 3279 (class 0 OID 0)
-- Dependencies: 238
-- Name: enm_nasz_bank_konto_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE enm_nasz_bank_konto_id_seq OWNED BY enm_nasz_bank_konto.id;


--
-- TOC entry 239 (class 1259 OID 9804526)
-- Name: enm_oc_typ; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_oc_typ (
    oc_przew_sped character varying NOT NULL
);


ALTER TABLE enm_oc_typ OWNER TO rm;

--
-- TOC entry 240 (class 1259 OID 9804532)
-- Name: enm_status_apk_mobilnej; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_status_apk_mobilnej (
    id smallint NOT NULL,
    nazwa character varying
);


ALTER TABLE enm_status_apk_mobilnej OWNER TO rm;

--
-- TOC entry 241 (class 1259 OID 9804538)
-- Name: enm_status_apk_mobilnej_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE enm_status_apk_mobilnej_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE enm_status_apk_mobilnej_id_seq OWNER TO rm;

--
-- TOC entry 3280 (class 0 OID 0)
-- Dependencies: 241
-- Name: enm_status_apk_mobilnej_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE enm_status_apk_mobilnej_id_seq OWNED BY enm_status_apk_mobilnej.id;


--
-- TOC entry 242 (class 1259 OID 9804540)
-- Name: enm_typ_wal_faktury; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_typ_wal_faktury (
    nazwa character varying NOT NULL
);


ALTER TABLE enm_typ_wal_faktury OWNER TO rm;

--
-- TOC entry 243 (class 1259 OID 9804546)
-- Name: enm_typ_zlecenia; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_typ_zlecenia (
    id smallint NOT NULL,
    nazwa character varying
);


ALTER TABLE enm_typ_zlecenia OWNER TO rm;

--
-- TOC entry 244 (class 1259 OID 9804552)
-- Name: enm_typ_zlecenia_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE enm_typ_zlecenia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE enm_typ_zlecenia_id_seq OWNER TO rm;

--
-- TOC entry 3281 (class 0 OID 0)
-- Dependencies: 244
-- Name: enm_typ_zlecenia_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE enm_typ_zlecenia_id_seq OWNED BY enm_typ_zlecenia.id;


--
-- TOC entry 245 (class 1259 OID 9804554)
-- Name: enm_wal_pln; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE enm_wal_pln (
    wal_pln character varying NOT NULL
);


ALTER TABLE enm_wal_pln OWNER TO rm;

--
-- TOC entry 246 (class 1259 OID 9804560)
-- Name: vw_biala_lista_wymag; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW vw_biala_lista_wymag AS
 SELECT dostawca.id,
    COALESCE(bl_akcept.wymagana, true) AS wymagana
   FROM (dostawca
     LEFT JOIN ( SELECT dostawca_biala_lista.kontrah_id,
            dostawca_biala_lista.wymagana
           FROM (dostawca_biala_lista
             LEFT JOIN ( SELECT dostawca_biala_lista_1.kontrah_id,
                    max(dostawca_biala_lista_1.czas_akcept) AS max_czas_akcept
                   FROM dostawca_biala_lista dostawca_biala_lista_1
                  GROUP BY dostawca_biala_lista_1.kontrah_id) czas ON ((dostawca_biala_lista.kontrah_id = czas.kontrah_id)))
          WHERE (dostawca_biala_lista.czas_akcept = czas.max_czas_akcept)) bl_akcept ON ((dostawca.id = bl_akcept.kontrah_id)));


ALTER TABLE vw_biala_lista_wymag OWNER TO rm;

--
-- TOC entry 247 (class 1259 OID 9804565)
-- Name: exc_dostawca; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW exc_dostawca AS
 SELECT dostawca.id,
    dostawca.dostawca_priorytet,
    dostawca.nazwa_przel,
    dostawca.koszt_typ_walut,
    dostawca.koszt_wal_pln,
    dostawca.bank_bic,
    dostawca.bank_syst_przek,
    dostawca.konto_eur,
    dostawca.konto_gbp,
    dostawca.konto_pln,
    dostawca.konto_sek,
    bia_list.wymagana AS biala_lista_wymag
   FROM (dostawca
     LEFT JOIN vw_biala_lista_wymag bia_list ON ((dostawca.id = bia_list.id)));


ALTER TABLE exc_dostawca OWNER TO rm;

--
-- TOC entry 248 (class 1259 OID 9804569)
-- Name: exc_klient; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW exc_klient AS
 SELECT klient.id,
    klient.sprzed_typ_walut,
    klient.klient_pl_zagr,
    klient.klient_priorytet,
    klient.ochrona,
    limit_staly.kwota AS limit_staly_kwota,
    limit_staly.termin AS limit_staly_termin,
    limit_tymcz.kwota AS limit_tymcz_kwota,
    limit_tymcz.termin AS limit_tymcz_termin,
    klient.plat_term_dni,
    klient.plat_term_typ,
    klient.term_zal_wymagany,
    klient.term_rozl_wymagany,
    klient.wymaga_kierowce,
    klient.wymaga_nr_rej,
    klient.max_spozn_metryki,
    klient.nasz_bank_eur,
    klient.nasz_bank_gbp,
    klient.nasz_bank_pln,
    klient.nasz_bank_sek,
    klient.data_wal_transp,
    klient.data_wal_zwyk
   FROM ((klient
     LEFT JOIN ( SELECT a.id,
            a.kontrah_id,
            a.autor_id,
            a.czas_akcept,
            a.kwota,
            a.termin,
            b.kontrah,
            b.max
           FROM (klient_limit_staly a
             LEFT JOIN ( SELECT klient_limit_staly.kontrah_id AS kontrah,
                    max(klient_limit_staly.czas_akcept) AS max
                   FROM klient_limit_staly
                  GROUP BY klient_limit_staly.kontrah_id) b ON ((a.kontrah_id = b.kontrah)))
          WHERE (a.czas_akcept = b.max)) limit_staly ON ((limit_staly.kontrah_id = klient.id)))
     LEFT JOIN ( SELECT a.id,
            a.kontrah_id,
            a.autor_id,
            a.czas_akcept,
            a.kwota,
            a.termin,
            b.kontrah,
            b.max
           FROM (klient_limit_tymcz a
             LEFT JOIN ( SELECT klient_limit_tymcz.kontrah_id AS kontrah,
                    max(klient_limit_tymcz.czas_akcept) AS max
                   FROM klient_limit_tymcz
                  GROUP BY klient_limit_tymcz.kontrah_id) b ON ((a.kontrah_id = b.kontrah)))
          WHERE (a.czas_akcept = b.max)) limit_tymcz ON ((limit_tymcz.kontrah_id = klient.id)));


ALTER TABLE exc_klient OWNER TO rm;

--
-- TOC entry 249 (class 1259 OID 9804574)
-- Name: exc_komp_zoom; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE exc_komp_zoom (
    id integer NOT NULL,
    ip_addr character varying NOT NULL,
    file_name character varying NOT NULL,
    zoom real NOT NULL
);


ALTER TABLE exc_komp_zoom OWNER TO rm;

--
-- TOC entry 250 (class 1259 OID 9804580)
-- Name: exc_komp_zoom_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE exc_komp_zoom_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE exc_komp_zoom_id_seq OWNER TO rm;

--
-- TOC entry 3282 (class 0 OID 0)
-- Dependencies: 250
-- Name: exc_komp_zoom_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE exc_komp_zoom_id_seq OWNED BY exc_komp_zoom.id;


--
-- TOC entry 251 (class 1259 OID 9804582)
-- Name: kontrahent_adres_krsp; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW kontrahent_adres_krsp AS
 SELECT kontrahent.id AS kontrah_id,
    adres.id AS adres_id,
    kraj.nazwa AS kraj_nazwa,
    kontrahent.vat_nr,
    ( SELECT (EXISTS ( SELECT klient.id,
                    klient.klient_priorytet,
                    klient.klient_kj,
                    klient.ochrona,
                    klient.uwagi,
                    klient.tabor_wym,
                    klient.kontr_aut_zmin1,
                    klient.kontr_aut_z0,
                    klient.kontr_aut_zplu1,
                    klient.kontr_aut_rmin1,
                    klient.kontr_aut_r0,
                    klient.kontr_aut_rplu1,
                    klient.klient_pl_zagr,
                    klient.sprzed_waluta,
                    klient.sprzed_typ_walut,
                    klient.plat_term_typ,
                    klient.plat_term_dni,
                    klient.aktywny,
                    klient.wymaga_kierowce,
                    klient.wymaga_nr_rej,
                    klient.nasz_bank_pln,
                    klient.nasz_bank_eur,
                    klient.nasz_bank_gbp,
                    klient.nasz_bank_sek,
                    klient.term_zal_wymagany,
                    klient.term_rozl_wymagany,
                    klient.max_spozn_metryki,
                    klient.data_wal_transp,
                    klient.data_wal_zwyk
                   FROM klient
                  WHERE (kontrahent.id = klient.id))) AS "exists") AS kli,
    ( SELECT (EXISTS ( SELECT przewoznik.id,
                    przewoznik.kj_stala,
                    przewoznik.grozny,
                    przewoznik.uwagi,
                    przewoznik.tabor_pos,
                    przewoznik.kj_tymcz,
                    przewoznik.kj_tymcz_term,
                    przewoznik.aktywny
                   FROM przewoznik
                  WHERE (kontrahent.id = przewoznik.id))) AS "exists") AS przew,
    kontrahent.nazwa_skrocona,
    adres.nazwa_firmy_pelna AS nazwa_firmy,
    miasto_kod_poczt_1.kod_poczt_1_id AS kod_1,
    adres.kod_2,
    miasto.id AS miasto_id,
    miasto.nazwa AS miasto,
    adres.ulica,
    adres.nr_domu,
    adres.nr_lokalu
   FROM (((((kontrahent
     JOIN adres ON ((kontrahent.id_adres_krsp = adres.id)))
     LEFT JOIN miasto_kod_poczt_1 ON ((adres.id_miasto_kod1 = miasto_kod_poczt_1.id)))
     LEFT JOIN miasto ON ((miasto_kod_poczt_1.miasto_id = miasto.id)))
     LEFT JOIN kod_poczt_1 ON (((kod_poczt_1.id)::text = (miasto_kod_poczt_1.kod_poczt_1_id)::text)))
     LEFT JOIN kraj ON (((kraj.id)::text = (kod_poczt_1.kraj_id)::text)));


ALTER TABLE kontrahent_adres_krsp OWNER TO rm;

--
-- TOC entry 252 (class 1259 OID 9804587)
-- Name: exc_kontrahent; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW exc_kontrahent AS
 SELECT kontrahent.id,
    kontrahent.skasowany,
    kontrahent.czas_utworz,
    czas.czas_utworz_grupy,
    kontrahent.nazwa_skrocona,
    kontrahent_adres_siedz.nazwa_firmy,
    kontrahent.nr_rejestrowy,
    kontrahent.vat_nr,
    kontrahent.vat_aktual,
    kontrahent.jezyk,
    kontrahent.nazwa_lim AS lim_nazwa,
    kontrahent.symf_nazwa,
    kontrahent.symf_konto_rozrach,
    kontrahent_adres_siedz.kraj_id AS siedz_kraj_skrot,
    kontrahent_adres_siedz.kraj_nazwa AS siedz_kraj_nazwa,
    concat(kontrahent_adres_siedz.kod_1, '-', kontrahent_adres_siedz.kod_2, ' ', kontrahent_adres_siedz.miasto) AS siedz_kod_miasto,
    concat(kontrahent_adres_siedz.ulica, ' ', kontrahent_adres_siedz.nr_domu) AS siedz_ulica_nr,
    kontrahent_adres_krsp.nazwa_firmy AS krsp_nazwa_firmy,
    kontrahent_adres_krsp.kraj_nazwa AS krsp_kraj_nazwa,
    concat(kontrahent_adres_krsp.kod_1, '-', kontrahent_adres_krsp.kod_2, ' ', kontrahent_adres_krsp.miasto) AS krsp_kod_miasto,
    concat(kontrahent_adres_krsp.ulica, ' ', kontrahent_adres_krsp.nr_domu) AS krsp_ulica_nr
   FROM (((kontrahent
     LEFT JOIN ( SELECT kontrahent_1.symf_nazwa,
            max(kontrahent_1.czas_utworz) AS czas_utworz_grupy
           FROM kontrahent kontrahent_1
          GROUP BY kontrahent_1.symf_nazwa) czas ON (((czas.symf_nazwa)::text = (kontrahent.symf_nazwa)::text)))
     LEFT JOIN kontrahent_adres_siedz ON ((kontrahent_adres_siedz.kontrah_id = kontrahent.id)))
     LEFT JOIN kontrahent_adres_krsp ON ((kontrahent_adres_krsp.kontrah_id = kontrahent.id)))
  WHERE (kontrahent.skasowany = false);


ALTER TABLE exc_kontrahent OWNER TO rm;

--
-- TOC entry 253 (class 1259 OID 9804592)
-- Name: przewoznik_lic_kraj; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE przewoznik_lic_kraj (
    id smallint NOT NULL,
    kontrah_id integer NOT NULL,
    autor_id integer NOT NULL,
    czas_akcept timestamp without time zone,
    termin date NOT NULL,
    numer character varying NOT NULL
);


ALTER TABLE przewoznik_lic_kraj OWNER TO rm;

--
-- TOC entry 254 (class 1259 OID 9804598)
-- Name: przewoznik_lic_maluch; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE przewoznik_lic_maluch (
    id smallint NOT NULL,
    kontrah_id integer NOT NULL,
    autor_id integer NOT NULL,
    czas_akcept timestamp without time zone,
    termin date,
    numer character varying
);


ALTER TABLE przewoznik_lic_maluch OWNER TO rm;

--
-- TOC entry 255 (class 1259 OID 9804604)
-- Name: przewoznik_lic_mnar; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE przewoznik_lic_mnar (
    id smallint NOT NULL,
    kontrah_id integer NOT NULL,
    autor_id integer NOT NULL,
    czas_akcept timestamp without time zone,
    termin date NOT NULL,
    numer character varying NOT NULL
);


ALTER TABLE przewoznik_lic_mnar OWNER TO rm;

--
-- TOC entry 256 (class 1259 OID 9804610)
-- Name: przewoznik_polisa_oc; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE przewoznik_polisa_oc (
    id smallint NOT NULL,
    kontrah_id integer NOT NULL,
    autor_id integer NOT NULL,
    czas_akcept timestamp without time zone,
    suma integer NOT NULL,
    waluta character varying DEFAULT 'PLN'::character varying NOT NULL,
    termin date DEFAULT '-infinity'::date NOT NULL,
    wylacz character varying,
    rynki character varying NOT NULL,
    przew_sped character varying NOT NULL
);


ALTER TABLE przewoznik_polisa_oc OWNER TO rm;

--
-- TOC entry 257 (class 1259 OID 9804618)
-- Name: exc_przewoznik; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW exc_przewoznik AS
 SELECT przewoznik.id,
    przewoznik.kj_stala,
    przewoznik.kj_tymcz,
    przewoznik.kj_tymcz_term,
    przewoznik.grozny,
    lic_mnar.termin AS lic_mnar_termin,
    lic_mnar.numer AS lic_mnar_numer,
    lic_kraj.termin AS lic_kraj_termin,
    lic_kraj.numer AS lic_kraj_numer,
    lic_maluch.termin AS lic_maluch_termin,
    lic_maluch.numer AS lic_maluch_numer,
    polisa_oc.przew_sped AS oc_przew_sped,
    polisa_oc.suma AS oc_suma,
    polisa_oc.termin AS oc_termin,
    polisa_oc.wylacz AS oc_wylacz,
    polisa_oc.rynki AS oc_rynki,
    kontrahent_adres_siedz.kraj_id,
    kontrahent_adres_siedz.kraj_nazwa,
    kontrahent_adres_siedz.kod_1,
    kontrahent_adres_siedz.kod_2,
    kontrahent_adres_siedz.miasto,
    kontrahent_adres_siedz.ulica,
    kontrahent_adres_siedz.nr_domu
   FROM (((((przewoznik
     LEFT JOIN kontrahent_adres_siedz ON ((kontrahent_adres_siedz.kontrah_id = przewoznik.id)))
     LEFT JOIN ( SELECT a.id,
            a.kontrah_id,
            a.autor_id,
            a.czas_akcept,
            a.suma,
            a.waluta,
            a.termin,
            a.wylacz,
            a.rynki,
            a.przew_sped,
            b.kontrah,
            b.max
           FROM (przewoznik_polisa_oc a
             LEFT JOIN ( SELECT przewoznik_polisa_oc.kontrah_id AS kontrah,
                    max(przewoznik_polisa_oc.czas_akcept) AS max
                   FROM przewoznik_polisa_oc
                  GROUP BY przewoznik_polisa_oc.kontrah_id) b ON ((a.kontrah_id = b.kontrah)))
          WHERE (a.czas_akcept = b.max)) polisa_oc ON ((polisa_oc.kontrah_id = przewoznik.id)))
     LEFT JOIN ( SELECT a.id,
            a.kontrah_id,
            a.autor_id,
            a.czas_akcept,
            a.termin,
            a.numer,
            b.kontrah,
            b.max
           FROM (przewoznik_lic_mnar a
             LEFT JOIN ( SELECT przewoznik_lic_mnar.kontrah_id AS kontrah,
                    max(przewoznik_lic_mnar.czas_akcept) AS max
                   FROM przewoznik_lic_mnar
                  GROUP BY przewoznik_lic_mnar.kontrah_id) b ON ((a.kontrah_id = b.kontrah)))
          WHERE (a.czas_akcept = b.max)) lic_mnar ON ((lic_mnar.kontrah_id = przewoznik.id)))
     LEFT JOIN ( SELECT a.id,
            a.kontrah_id,
            a.autor_id,
            a.czas_akcept,
            a.termin,
            a.numer,
            b.kontrah,
            b.max
           FROM (przewoznik_lic_kraj a
             LEFT JOIN ( SELECT przewoznik_lic_kraj.kontrah_id AS kontrah,
                    max(przewoznik_lic_kraj.czas_akcept) AS max
                   FROM przewoznik_lic_kraj
                  GROUP BY przewoznik_lic_kraj.kontrah_id) b ON ((a.kontrah_id = b.kontrah)))
          WHERE (a.czas_akcept = b.max)) lic_kraj ON ((lic_kraj.kontrah_id = przewoznik.id)))
     LEFT JOIN ( SELECT a.id,
            a.kontrah_id,
            a.autor_id,
            a.czas_akcept,
            a.termin,
            a.numer,
            b.kontrah,
            b.max
           FROM (przewoznik_lic_maluch a
             LEFT JOIN ( SELECT przewoznik_lic_maluch.kontrah_id AS kontrah,
                    max(przewoznik_lic_maluch.czas_akcept) AS max
                   FROM przewoznik_lic_maluch
                  GROUP BY przewoznik_lic_maluch.kontrah_id) b ON ((a.kontrah_id = b.kontrah)))
          WHERE (a.czas_akcept = b.max)) lic_maluch ON ((lic_maluch.kontrah_id = przewoznik.id)));


ALTER TABLE exc_przewoznik OWNER TO rm;

--
-- TOC entry 258 (class 1259 OID 9804623)
-- Name: samochod; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE samochod (
    id integer NOT NULL,
    skasowany boolean DEFAULT false NOT NULL,
    czas_ost_wykorz timestamp without time zone NOT NULL,
    sam_nr_rej character varying NOT NULL,
    przewoz_id integer,
    uwagi character varying
);


ALTER TABLE samochod OWNER TO rm;

--
-- TOC entry 259 (class 1259 OID 9804630)
-- Name: uzytkownik_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE uzytkownik_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE uzytkownik_id_seq OWNER TO rm;

--
-- TOC entry 260 (class 1259 OID 9804632)
-- Name: uzytkownik; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE uzytkownik (
    id integer DEFAULT nextval('uzytkownik_id_seq'::regclass) NOT NULL,
    skasowany boolean DEFAULT false NOT NULL,
    imie character varying(255) NOT NULL,
    nazwisko character varying(255) NOT NULL,
    login character varying NOT NULL,
    haslo character varying(255) NOT NULL,
    grupa_id smallint,
    gsm_sluzbowy character varying(255),
    gsm_prywatny character varying(255),
    tel_domowy character varying(255),
    email character varying(255),
    nied_gsm_od timestamp without time zone,
    nied_gsm_do timestamp without time zone,
    urzadzenie_id character varying(255),
    grupauzytkownikow_id bigint,
    filtry text,
    konfiguracja text,
    spedytor boolean DEFAULT false NOT NULL
);


ALTER TABLE uzytkownik OWNER TO rm;

--
-- TOC entry 261 (class 1259 OID 9804641)
-- Name: zlec_autoryzacja; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlec_autoryzacja (
    id_zlec integer NOT NULL,
    autoryz character varying
);


ALTER TABLE zlec_autoryzacja OWNER TO rm;

--
-- TOC entry 262 (class 1259 OID 9804647)
-- Name: zlec_kierowca; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlec_kierowca (
    id_zlec integer NOT NULL,
    kier_nazw character varying,
    kier_imie character varying,
    kier_dow character varying,
    kier_praw_jaz character varying,
    kier_id integer,
    samoch_wlasc integer
);


ALTER TABLE zlec_kierowca OWNER TO rm;

--
-- TOC entry 263 (class 1259 OID 9804653)
-- Name: zlecenie; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlecenie (
    id integer NOT NULL,
    nr_kor smallint,
    nr_tymcz integer,
    zlec_typ character varying,
    data_wyst timestamp without time zone,
    data_utworz timestamp without time zone,
    data_anl timestamp without time zone,
    klient_id integer,
    przewoznik_id integer,
    podwykon_id integer,
    kli_zlec_nr character varying,
    kli_cena real,
    kli_wal character varying,
    kli_wal_typ character varying,
    kli_vat real,
    kli_term_zapl smallint,
    przew_cena real,
    przew_wal character varying,
    przew_wal_typ character varying,
    prz_vat real,
    prz_term_zapl smallint,
    sam_nr_rej character varying,
    nacz_nr_rej character varying,
    uwagi_spec character varying,
    sped_kli integer,
    sped_auto integer,
    marza real,
    minus boolean DEFAULT false NOT NULL
);


ALTER TABLE zlecenie OWNER TO rm;

SET search_path = smartloc, pg_catalog;

--
-- TOC entry 264 (class 1259 OID 9804660)
-- Name: zlecenie_monitorowane; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE zlecenie_monitorowane (
    nr_zlec_naszego integer NOT NULL,
    start timestamp without time zone,
    koniec timestamp without time zone DEFAULT '2038-01-19 03:14:07'::timestamp without time zone,
    status character(1) DEFAULT 'p'::bpchar,
    czas_dojazdu integer
);


ALTER TABLE zlecenie_monitorowane OWNER TO rm;

SET search_path = public, pg_catalog;

--
-- TOC entry 265 (class 1259 OID 9804665)
-- Name: exc_zlecenie; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW exc_zlecenie AS
 SELECT zlecenie_trp.id_zlec,
    zlecenie_trp.nr_zlec_naszego,
    zlecenie.zlec_typ,
    zlecenie.nr_tymcz,
    zlecenie_trp.nr_korekty,
    zlecenie.data_wyst,
    zlecenie.data_utworz,
    zlecenie.data_anl,
    zlecenie_trp.spec,
    zlecenie_trp.rynek,
    NULL::text AS czesc_przerz,
    klienci.nazwa_skrocona AS klient,
    przewoznicy.nazwa_skrocona AS przewoznik,
    ( SELECT kontrahent.nazwa_skrocona
           FROM kontrahent
          WHERE (kontrahent.id = zlecenie.podwykon_id)) AS podwyk,
    zlecenie_trp.wlasc_samoch,
    samochod.sam_nr_rej,
    zlecenie.nacz_nr_rej,
    zlec_kierowca.kier_nazw,
    zlec_kierowca.kier_imie,
    zlec_kierowca.kier_dow,
    zlec_kierowca.kier_praw_jaz,
    zlecenie_trp.kier_id,
    COALESCE(zlecenie_trp.rej_zal_kod, zalad_1.kod_1, NULL::character varying) AS zal_kod,
    string_to_array(COALESCE(zlecenie_trp.rej_zal_adr, (zalad_all_adr.adres_razem)::character varying, NULL::character varying)) AS zal_adr,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_start_data, zalad_1.klient_end_data) AS zal_kli_start_data,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_end_data, zalad_1.klient_end_data) AS zal_kli_end_data,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_start_godz, zalad_1.klient_start_godz) AS zal_kli_start_godz,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_kli_end_godz, zalad_1.klient_end_godz) AS zal_kli_end_godz,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_start_data, zalad_1.przew_end_data) AS zal_przew_start_data,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_end_data, zalad_1.przew_end_data) AS zal_przew_end_data,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_start_godz, zalad_1.przew_end_godz) AS zal_przew_start_godz,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_zal_przew_end_godz, zalad_1.przew_end_godz) AS zal_przew_end_godz,
    zlecenie_trp.odpr_granica,
    zlecenie_trp.granica_przejs,
    zlecenie_trp.odpr_ostat,
    COALESCE(zlecenie_trp.rej_rozl_kod, rozlad_1.kod_1, NULL::character varying) AS rozl_kod,
    string_to_array(COALESCE(zlecenie_trp.rej_rozl_adr, (rozlad_all_adr.adres_razem)::character varying, NULL::character varying)) AS rozl_adr,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_start_data, rozlad_1.klient_end_data) AS rozl_kli_start_data,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_end_data, (kli_end_zlec.date_time)::date) AS rozl_kli_end_data,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_start_godz, rozlad_1.klient_start_godz) AS rozl_kli_start_godz,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_kli_end_godz, NULLIF((kli_end_zlec.date_time)::time without time zone, '23:59:59'::time without time zone)) AS rozl_kli_end_godz,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_start_data, rozlad_1.przew_end_data) AS rozl_przew_start_data,
    trp_order_date(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_end_data, rozlad_1.przew_end_data) AS rozl_przew_end_data,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_start_godz, rozlad_1.przew_end_godz) AS rozl_przew_start_godz,
    trp_order_time(zlecenie_trp.rej_zal_przew_start_data, zlecenie_trp.rej_rozl_przew_end_godz, rozlad_1.przew_end_godz) AS rozl_przew_end_godz,
    zlecenie_trp.typ_nacz,
    zlecenie_trp.ladunek_wart,
    zlecenie_trp.ladunek,
    zlecenie_trp.nr_referencyjny,
    string_to_array(zlecenie.uwagi_spec) AS uwagi_spec,
    zlecenie.kli_cena,
    zlecenie.kli_wal,
    zlecenie.kli_wal_typ,
    zlecenie.kli_vat,
    zlecenie.przew_cena,
    zlecenie.przew_wal_typ,
    zlecenie.przew_wal,
    zlecenie.prz_term_zapl,
    zlecenie_trp.prom_cena,
    zlecenie_trp.prom_wal,
    zlecenie.marza,
    zlecenie.minus,
    sped_klient.login AS sped_kli,
    sped_przew.login AS sped_auto,
    zlecenie_trp.druk,
    zlecenie_trp.druk_przed_anl,
    string_to_array(zlec_autoryzacja.autoryz) AS autoryz,
    zlecenie_trp.sggl,
    zlecenie_trp.metr_zal_start_data,
    zlecenie_trp.metr_zal_start_godz,
    zlecenie_trp.metr_zal_end_data,
    zlecenie_trp.metr_zal_end_godz,
    zlecenie_trp.metr_zal_spozn,
    zlecenie_trp.metr_rozl_start_data,
    zlecenie_trp.metr_rozl_start_godz,
    zlecenie_trp.metr_rozl_end_data,
    zlecenie_trp.metr_rozl_end_godz,
    zlecenie_trp.metr_rozl_spozn,
    zlecenie_trp.metr_uch_przew,
    zlecenie_trp.metr_uch_kli,
    zlecenie_trp.metr_okoliczn,
    string_to_array(zlecenie_trp.metr_uch_przew_opis) AS metr_uch_przew_opis
   FROM (((((((((((((((zlecenie
     LEFT JOIN zlecenie_trp ON ((zlecenie_trp.id_zlec = zlecenie.id)))
     LEFT JOIN smartloc.zlecenie_monitorowane ON ((zlecenie_monitorowane.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego)))
     LEFT JOIN ( SELECT kontrahent.id,
            kontrahent.nazwa_skrocona
           FROM kontrahent) klienci ON ((klienci.id = zlecenie.klient_id)))
     LEFT JOIN ( SELECT kontrahent.id,
            kontrahent.nazwa_skrocona
           FROM kontrahent) przewoznicy ON ((przewoznicy.id = zlecenie.przewoznik_id)))
     LEFT JOIN ( SELECT adr_all_zaladunek.nr_zlec_naszego,
            array_to_string(array_agg(concat(adr_all_zaladunek.nazwa_firmy, ', ', adr_all_zaladunek.kod_1, adr_all_zaladunek.kod_2, ' ', adr_all_zaladunek.miasto, ', ', adr_all_zaladunek.ulica, ' ', adr_all_zaladunek.nr_domu, adr_all_zaladunek.nr_lokalu, ( SELECT
                        CASE
                            WHEN (adr_all_zaladunek.uwagi IS NULL) THEN ''::text
                            WHEN ((adr_all_zaladunek.uwagi)::text = ''::text) THEN ''::text
                            ELSE concat(' - UWAGA: ', adr_all_zaladunek.uwagi)
                        END AS concat))), 'zzz'::text) AS adres_razem
           FROM adr_all_zaladunek
          GROUP BY adr_all_zaladunek.nr_zlec_naszego) zalad_all_adr ON ((zlecenie_trp.nr_zlec_naszego = zalad_all_adr.nr_zlec_naszego)))
     LEFT JOIN ( SELECT adr_all_rozladunek.nr_zlec_naszego,
            array_to_string(array_agg(concat(adr_all_rozladunek.nazwa_firmy, ', ', adr_all_rozladunek.kod_1, adr_all_rozladunek.kod_2, ' ', adr_all_rozladunek.miasto, ', ', adr_all_rozladunek.ulica, ' ', adr_all_rozladunek.nr_domu, adr_all_rozladunek.nr_lokalu, ( SELECT
                        CASE
                            WHEN (adr_all_rozladunek.uwagi IS NULL) THEN ''::text
                            WHEN ((adr_all_rozladunek.uwagi)::text = ''::text) THEN ''::text
                            ELSE concat(' - UWAGA: ', adr_all_rozladunek.uwagi)
                        END AS concat))), 'zzz'::text) AS adres_razem
           FROM adr_all_rozladunek
          GROUP BY adr_all_rozladunek.nr_zlec_naszego) rozlad_all_adr ON ((zlecenie_trp.nr_zlec_naszego = rozlad_all_adr.nr_zlec_naszego)))
     LEFT JOIN ( SELECT adr_zaladunek.nr_zlec_naszego,
            adr_zaladunek.kolejnosc_dojazdu,
            adr_zaladunek.zrealizowane,
            adr_zaladunek.klient_start_data,
            adr_zaladunek.klient_start_godz,
            adr_zaladunek.klient_end_data,
            adr_zaladunek.klient_end_godz,
            adr_zaladunek.przew_start_data,
            adr_zaladunek.przew_start_godz,
            adr_zaladunek.przew_end_data,
            adr_zaladunek.przew_end_godz,
            adr_zaladunek.nazwa_firmy,
            adr_zaladunek.kod_1,
            adr_zaladunek.miasto
           FROM adr_zaladunek
          WHERE (adr_zaladunek.kolejnosc_dojazdu = 1)) zalad_1 ON ((zalad_1.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego)))
     LEFT JOIN ( SELECT adr_rozladunek.nr_zlec_naszego,
            adr_rozladunek.kolejnosc_dojazdu,
            adr_rozladunek.zrealizowane,
            adr_rozladunek.klient_start_data,
            adr_rozladunek.klient_start_godz,
            adr_rozladunek.klient_end_data,
            adr_rozladunek.klient_end_godz,
            adr_rozladunek.przew_start_data,
            adr_rozladunek.przew_start_godz,
            adr_rozladunek.przew_end_data,
            adr_rozladunek.przew_end_godz,
            adr_rozladunek.nazwa_firmy,
            adr_rozladunek.kod_1,
            adr_rozladunek.miasto
           FROM adr_rozladunek
          WHERE (adr_rozladunek.kolejnosc_dojazdu = 1)) rozlad_1 ON ((rozlad_1.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego)))
     LEFT JOIN ( SELECT zlec_adresy.id_zlec,
            zlec_adresy.zal_rozl,
            zlec_adresy.kolejnosc_dojazdu,
            zlec_adresy.klient_end_data,
            zlec_adresy.klient_end_godz,
            zlec_adresy.przew_end_data,
            zlec_adresy.przew_end_godz
           FROM zlec_adresy
          WHERE (zlec_adresy.zrealizowane = false)
          ORDER BY zlec_adresy.zal_rozl, zlec_adresy.kolejnosc_dojazdu
         LIMIT 1) nastepne_miejsce ON ((nastepne_miejsce.id_zlec = zlecenie_trp.id_zlec)))
     LEFT JOIN samochod ON (((samochod.sam_nr_rej)::text = (zlecenie.sam_nr_rej)::text)))
     LEFT JOIN ( SELECT uzytkownik.id,
            uzytkownik.login
           FROM uzytkownik) sped_przew ON ((zlecenie.sped_auto = sped_przew.id)))
     LEFT JOIN ( SELECT uzytkownik.id,
            uzytkownik.login
           FROM uzytkownik) sped_klient ON ((zlecenie.sped_kli = sped_klient.id)))
     LEFT JOIN zlec_autoryzacja ON ((zlecenie.id = zlec_autoryzacja.id_zlec)))
     LEFT JOIN ( SELECT ke.id_zlec,
            max(ke.kli_end) AS date_time
           FROM ( SELECT zlec_adresy.id_zlec,
                    (COALESCE(zlec_adresy.klient_end_data, zlec_adresy.klient_start_data, 'infinity'::date) + COALESCE(zlec_adresy.klient_end_godz, zlec_adresy.klient_start_godz, '23:59:59'::time without time zone)) AS kli_end
                   FROM zlec_adresy
                  WHERE ((zlec_adresy.zal_rozl)::text = 'rozladunek'::text)) ke
          GROUP BY ke.id_zlec) kli_end_zlec ON ((zlecenie_trp.id_zlec = kli_end_zlec.id_zlec)))
     LEFT JOIN zlec_kierowca ON ((zlecenie.id = zlec_kierowca.id_zlec)))
  WHERE (NOT (zlecenie_trp.nr_zlec_naszego IS NULL))
  ORDER BY zlecenie_trp.nr_zlec_naszego;


ALTER TABLE exc_zlecenie OWNER TO rm;

--
-- TOC entry 266 (class 1259 OID 9804670)
-- Name: grupa_uprawnienia; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE grupa_uprawnienia (
    id smallint NOT NULL,
    nazwa character varying NOT NULL,
    polisa_oc boolean DEFAULT false NOT NULL,
    licencja boolean DEFAULT false NOT NULL,
    przew_kj_stala boolean DEFAULT false NOT NULL,
    przew_kj_tymcz boolean DEFAULT false NOT NULL,
    przew_prior_grozny boolean DEFAULT false NOT NULL,
    limit_staly boolean DEFAULT false NOT NULL,
    limit_tymcz boolean DEFAULT false NOT NULL,
    kontrola_aut boolean DEFAULT false NOT NULL,
    term_zal_rozl boolean DEFAULT false NOT NULL,
    bank_ksieg boolean DEFAULT false NOT NULL,
    autoryz_zlecenia boolean DEFAULT false NOT NULL,
    kli_chroniony boolean DEFAULT false NOT NULL,
    kli_prior boolean DEFAULT false NOT NULL,
    kli_kj boolean DEFAULT false NOT NULL,
    biala_lista boolean DEFAULT false NOT NULL
);


ALTER TABLE grupa_uprawnienia OWNER TO rm;

--
-- TOC entry 267 (class 1259 OID 9804691)
-- Name: grupa_uprawnienia_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE grupa_uprawnienia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE grupa_uprawnienia_id_seq OWNER TO rm;

--
-- TOC entry 3284 (class 0 OID 0)
-- Dependencies: 267
-- Name: grupa_uprawnienia_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE grupa_uprawnienia_id_seq OWNED BY grupa_uprawnienia.id;


--
-- TOC entry 268 (class 1259 OID 9804693)
-- Name: grupa_uzytkownikow_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE grupa_uzytkownikow_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE grupa_uzytkownikow_id_seq OWNER TO rm;

--
-- TOC entry 269 (class 1259 OID 9804695)
-- Name: grupa_uzytkownikow; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE grupa_uzytkownikow (
    id bigint DEFAULT nextval('grupa_uzytkownikow_id_seq'::regclass) NOT NULL,
    nazwa character varying(255) NOT NULL,
    urzadzenie_id character varying(255)
);


ALTER TABLE grupa_uzytkownikow OWNER TO rm;

--
-- TOC entry 270 (class 1259 OID 9804702)
-- Name: kierowca; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE kierowca (
    id integer DEFAULT nextval(('public.kierowca_id_seq'::text)::regclass) NOT NULL,
    skasowany boolean DEFAULT false NOT NULL,
    czas_ost_wykorz timestamp without time zone,
    uwagi character varying,
    imie character varying NOT NULL,
    nazwisko character varying NOT NULL,
    dow_os character varying,
    prawo_jaz character varying,
    rodo_email_id integer
);


ALTER TABLE kierowca OWNER TO rm;

--
-- TOC entry 271 (class 1259 OID 9804710)
-- Name: kierowca_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE kierowca_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE kierowca_id_seq OWNER TO rm;

--
-- TOC entry 272 (class 1259 OID 9804712)
-- Name: kierowca_przewoznik; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE kierowca_przewoznik (
    kierowca_id integer NOT NULL,
    przewoznik_id integer NOT NULL
);


ALTER TABLE kierowca_przewoznik OWNER TO rm;

--
-- TOC entry 273 (class 1259 OID 9804715)
-- Name: kierowca_przewoznik_kierowca_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE kierowca_przewoznik_kierowca_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE kierowca_przewoznik_kierowca_id_seq OWNER TO rm;

--
-- TOC entry 3285 (class 0 OID 0)
-- Dependencies: 273
-- Name: kierowca_przewoznik_kierowca_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE kierowca_przewoznik_kierowca_id_seq OWNED BY kierowca_przewoznik.kierowca_id;


--
-- TOC entry 274 (class 1259 OID 9804717)
-- Name: kierowca_przewoznik_przewoznik_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE kierowca_przewoznik_przewoznik_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE kierowca_przewoznik_przewoznik_id_seq OWNER TO rm;

--
-- TOC entry 3286 (class 0 OID 0)
-- Dependencies: 274
-- Name: kierowca_przewoznik_przewoznik_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE kierowca_przewoznik_przewoznik_id_seq OWNED BY kierowca_przewoznik.przewoznik_id;


--
-- TOC entry 275 (class 1259 OID 9804719)
-- Name: klient_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE klient_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE klient_id_seq OWNER TO rm;

--
-- TOC entry 276 (class 1259 OID 9804721)
-- Name: konfiguracja; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE konfiguracja (
    id bigint NOT NULL,
    pref_gsm character varying,
    czas_czek_1 smallint DEFAULT 5,
    czas_czek_2 smallint DEFAULT 5,
    priorafontkol integer,
    priorbfontkol integer,
    priorcfontkol integer,
    prioratlokol integer,
    priorbtlokol integer,
    priorctlokol integer,
    kj1fontkol integer,
    kj2fontkol integer,
    kj3fontkol integer,
    kj1tlokol integer,
    kj2tlokol integer,
    kj3tlokol integer,
    cb_max_spozn_metr smallint DEFAULT 20 NOT NULL
);


ALTER TABLE konfiguracja OWNER TO rm;

--
-- TOC entry 277 (class 1259 OID 9804730)
-- Name: kontakt_do_kontrahenta_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE kontakt_do_kontrahenta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE kontakt_do_kontrahenta_id_seq OWNER TO rm;

--
-- TOC entry 278 (class 1259 OID 9804732)
-- Name: kontakt_do_kontrahenta; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE kontakt_do_kontrahenta (
    id bigint DEFAULT nextval('kontakt_do_kontrahenta_id_seq'::regclass) NOT NULL,
    pozycja integer NOT NULL,
    telefon character varying,
    telefon_ekr character varying,
    imie character varying,
    nazwisko character varying,
    opis character varying,
    stanowisko character varying,
    faks character varying,
    email character varying,
    kontrahent_id integer,
    uzytkownik_id integer,
    nowy boolean DEFAULT false,
    kierowca_id integer,
    czas_ost_wykorz timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT kontakt_do_kontrahenta_chk CHECK ((((NOT (kontrahent_id IS NULL)) AND (uzytkownik_id IS NULL) AND (kierowca_id IS NULL)) OR ((kontrahent_id IS NULL) AND (NOT (uzytkownik_id IS NULL)) AND (kierowca_id IS NULL)) OR ((kontrahent_id IS NULL) AND (uzytkownik_id IS NULL) AND (NOT (kierowca_id IS NULL)))))
);


ALTER TABLE kontakt_do_kontrahenta OWNER TO rm;

--
-- TOC entry 279 (class 1259 OID 9804742)
-- Name: kontrahent_id_korespond_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE kontrahent_id_korespond_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE kontrahent_id_korespond_seq OWNER TO rm;

--
-- TOC entry 280 (class 1259 OID 9804744)
-- Name: kontrahent_id_siedziba_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE kontrahent_id_siedziba_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE kontrahent_id_siedziba_seq OWNER TO rm;

--
-- TOC entry 281 (class 1259 OID 9804746)
-- Name: lista_tab_powiazane; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE lista_tab_powiazane (
    id integer NOT NULL,
    tab_lista character varying NOT NULL,
    tab_powiaz character varying NOT NULL,
    kol_powiaz character varying NOT NULL,
    typ_powiaz character varying NOT NULL
);


ALTER TABLE lista_tab_powiazane OWNER TO rm;

--
-- TOC entry 282 (class 1259 OID 9804752)
-- Name: miasto_kod_pocztowy1_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE miasto_kod_pocztowy1_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE miasto_kod_pocztowy1_id_seq OWNER TO rm;

--
-- TOC entry 3287 (class 0 OID 0)
-- Dependencies: 282
-- Name: miasto_kod_pocztowy1_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE miasto_kod_pocztowy1_id_seq OWNED BY miasto_kod_poczt_1.id;


--
-- TOC entry 283 (class 1259 OID 9804754)
-- Name: miasto_kod_pocztowy1_kod_pocztowy_1_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE miasto_kod_pocztowy1_kod_pocztowy_1_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE miasto_kod_pocztowy1_kod_pocztowy_1_id_seq OWNER TO rm;

--
-- TOC entry 284 (class 1259 OID 9804756)
-- Name: miejsce_zal_rozl_id_klient_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE miejsce_zal_rozl_id_klient_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE miejsce_zal_rozl_id_klient_seq OWNER TO rm;

--
-- TOC entry 285 (class 1259 OID 9804758)
-- Name: miejsce_zal_rozl_id_kontrah_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE miejsce_zal_rozl_id_kontrah_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE miejsce_zal_rozl_id_kontrah_seq OWNER TO rm;

--
-- TOC entry 286 (class 1259 OID 9804760)
-- Name: nacz_przew_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE nacz_przew_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE nacz_przew_id_seq OWNER TO rm;

--
-- TOC entry 287 (class 1259 OID 9804762)
-- Name: nacz_przew; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE nacz_przew (
    id integer DEFAULT nextval('nacz_przew_id_seq'::regclass) NOT NULL,
    nr_rej_naczepa character varying NOT NULL,
    id_przewoz character varying NOT NULL
);


ALTER TABLE nacz_przew OWNER TO rm;

--
-- TOC entry 3288 (class 0 OID 0)
-- Dependencies: 287
-- Name: TABLE nacz_przew; Type: COMMENT; Schema: public; Owner: rm
--

COMMENT ON TABLE nacz_przew IS 'Tablica laczaca naczepy i ich wlascicieli.
1 wlasciciel dla kazdej naczepy.
Nr rej duzymi literami - znaki tylko z [A-Z] i [0-9].';


--
-- TOC entry 288 (class 1259 OID 9804769)
-- Name: naczepa; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE naczepa (
    nacz_nr_rej character varying NOT NULL,
    skasowany boolean DEFAULT false NOT NULL,
    czas_ost_wykorz timestamp without time zone NOT NULL,
    przewoz_id integer,
    uwagi character varying
);


ALTER TABLE naczepa OWNER TO rm;

--
-- TOC entry 289 (class 1259 OID 9804776)
-- Name: oc_tow_wylaczone_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE oc_tow_wylaczone_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 999
    CACHE 1;


ALTER TABLE oc_tow_wylaczone_id_seq OWNER TO rm;

--
-- TOC entry 290 (class 1259 OID 9804778)
-- Name: oc_tow_wylaczone; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE oc_tow_wylaczone (
    id integer DEFAULT nextval('oc_tow_wylaczone_id_seq'::regclass) NOT NULL,
    poz_porz integer NOT NULL,
    nazwa character varying
);


ALTER TABLE oc_tow_wylaczone OWNER TO rm;

--
-- TOC entry 291 (class 1259 OID 9804785)
-- Name: param_auta; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE param_auta (
    id integer DEFAULT nextval(('public.param_auta_id_seq'::text)::regclass) NOT NULL,
    poz_porz integer NOT NULL,
    rodzaj character varying NOT NULL,
    wartosc character varying NOT NULL
);


ALTER TABLE param_auta OWNER TO rm;

--
-- TOC entry 292 (class 1259 OID 9804792)
-- Name: param_auta_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE param_auta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE param_auta_id_seq OWNER TO rm;

--
-- TOC entry 293 (class 1259 OID 9804794)
-- Name: parametry_auta; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE parametry_auta (
    id integer DEFAULT nextval(('public.parametry_auta_id_seq'::text)::regclass) NOT NULL,
    poz_porz integer NOT NULL,
    rodzaj_id integer NOT NULL,
    wartosc character varying NOT NULL
);


ALTER TABLE parametry_auta OWNER TO rm;

--
-- TOC entry 294 (class 1259 OID 9804801)
-- Name: parametry_auta_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE parametry_auta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE parametry_auta_id_seq OWNER TO rm;

--
-- TOC entry 295 (class 1259 OID 9804803)
-- Name: parametry_auta_rodzaj; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE parametry_auta_rodzaj (
    id integer DEFAULT nextval(('public.parametry_auta_rodzaj_id_seq'::text)::regclass) NOT NULL,
    rodzaj_parametru character varying NOT NULL
);


ALTER TABLE parametry_auta_rodzaj OWNER TO rm;

--
-- TOC entry 296 (class 1259 OID 9804810)
-- Name: parametry_auta_rodzaj_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE parametry_auta_rodzaj_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE parametry_auta_rodzaj_id_seq OWNER TO rm;

--
-- TOC entry 297 (class 1259 OID 9804812)
-- Name: prom_trasa; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE prom_trasa (
    id smallint NOT NULL,
    usunieta boolean DEFAULT false NOT NULL,
    posrednik_armat integer NOT NULL,
    armator character varying NOT NULL,
    kod_wyplyniecia character varying NOT NULL,
    port_wyplyniecia character varying NOT NULL,
    kod_docelowy character varying NOT NULL,
    port_docelowy character varying NOT NULL
);


ALTER TABLE prom_trasa OWNER TO rm;

--
-- TOC entry 298 (class 1259 OID 9804819)
-- Name: prom_trasa_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE prom_trasa_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE prom_trasa_id_seq OWNER TO rm;

--
-- TOC entry 3289 (class 0 OID 0)
-- Dependencies: 298
-- Name: prom_trasa_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE prom_trasa_id_seq OWNED BY prom_trasa.id;


--
-- TOC entry 299 (class 1259 OID 9804821)
-- Name: przewoznik_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE przewoznik_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE przewoznik_id_seq OWNER TO rm;

--
-- TOC entry 300 (class 1259 OID 9804823)
-- Name: przewoznik_lic_kraj_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE przewoznik_lic_kraj_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE przewoznik_lic_kraj_id_seq OWNER TO rm;

--
-- TOC entry 3290 (class 0 OID 0)
-- Dependencies: 300
-- Name: przewoznik_lic_kraj_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE przewoznik_lic_kraj_id_seq OWNED BY przewoznik_lic_kraj.id;


--
-- TOC entry 301 (class 1259 OID 9804825)
-- Name: przewoznik_lic_maluch_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE przewoznik_lic_maluch_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE przewoznik_lic_maluch_id_seq OWNER TO rm;

--
-- TOC entry 3291 (class 0 OID 0)
-- Dependencies: 301
-- Name: przewoznik_lic_maluch_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE przewoznik_lic_maluch_id_seq OWNED BY przewoznik_lic_maluch.id;


--
-- TOC entry 302 (class 1259 OID 9804827)
-- Name: przewoznik_lic_mnar_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE przewoznik_lic_mnar_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE przewoznik_lic_mnar_id_seq OWNER TO rm;

--
-- TOC entry 3292 (class 0 OID 0)
-- Dependencies: 302
-- Name: przewoznik_lic_mnar_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE przewoznik_lic_mnar_id_seq OWNED BY przewoznik_lic_mnar.id;


--
-- TOC entry 303 (class 1259 OID 9804829)
-- Name: przewoznik_polisa_oc_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE przewoznik_polisa_oc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE przewoznik_polisa_oc_id_seq OWNER TO rm;

--
-- TOC entry 3293 (class 0 OID 0)
-- Dependencies: 303
-- Name: przewoznik_polisa_oc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE przewoznik_polisa_oc_id_seq OWNED BY przewoznik_polisa_oc.id;


--
-- TOC entry 304 (class 1259 OID 9804831)
-- Name: przewoznik_polisa_oc_kontrah_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE przewoznik_polisa_oc_kontrah_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE przewoznik_polisa_oc_kontrah_id_seq OWNER TO rm;

--
-- TOC entry 3294 (class 0 OID 0)
-- Dependencies: 304
-- Name: przewoznik_polisa_oc_kontrah_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE przewoznik_polisa_oc_kontrah_id_seq OWNED BY przewoznik_polisa_oc.kontrah_id;


--
-- TOC entry 305 (class 1259 OID 9804833)
-- Name: restrykcje; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE restrykcje (
    id integer DEFAULT nextval(('public.restrykcje_id_seq'::text)::regclass) NOT NULL,
    utworz timestamp without time zone NOT NULL,
    usun timestamp without time zone,
    autoryz character(2),
    nr_zlecenia integer,
    uwagi character varying,
    klient_id integer,
    miejsce_id integer,
    przewoz_id integer,
    nacz_nr_rej character varying,
    xl_certyf boolean DEFAULT false,
    typ_nacz_id integer
);


ALTER TABLE restrykcje OWNER TO rm;

--
-- TOC entry 306 (class 1259 OID 9804841)
-- Name: restrykcje_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE restrykcje_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE restrykcje_id_seq OWNER TO rm;

--
-- TOC entry 307 (class 1259 OID 9804843)
-- Name: rozmowa_archiwum_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE rozmowa_archiwum_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE rozmowa_archiwum_id_seq OWNER TO rm;

--
-- TOC entry 308 (class 1259 OID 9804845)
-- Name: rozmowa_archiwum; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE rozmowa_archiwum (
    id bigint DEFAULT nextval('rozmowa_archiwum_id_seq'::regclass) NOT NULL,
    calling character varying(255),
    called character varying(255),
    delivered timestamp without time zone,
    established timestamp without time zone,
    connection_cleared timestamp without time zone,
    failed timestamp without time zone,
    kontrahent_id bigint,
    uzytkownik_id integer
);


ALTER TABLE rozmowa_archiwum OWNER TO rm;

--
-- TOC entry 309 (class 1259 OID 9804852)
-- Name: rozmowa_bufor; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE rozmowa_bufor (
    call_id bigint,
    invoke_id integer,
    calling character varying(255),
    called character varying(255),
    event_type integer,
    request_answer_call timestamp without time zone,
    network_reached timestamp without time zone,
    request_make_call timestamp without time zone,
    initiated timestamp without time zone,
    delivered timestamp without time zone,
    established timestamp without time zone,
    connection_cleared timestamp without time zone,
    failed timestamp without time zone,
    cause character varying(255),
    private_data character varying(255),
    kontrahent_id bigint,
    il_przek smallint DEFAULT 0 NOT NULL,
    uzytkownik_id integer,
    rodzaj_id character(1) NOT NULL,
    id bigint NOT NULL,
    status smallint NOT NULL,
    event_class integer,
    uzytkownik_login character varying,
    czas_wstaw timestamp without time zone DEFAULT now(),
    kontakt_do_kontrahenta_id bigint
);


ALTER TABLE rozmowa_bufor OWNER TO rm;

--
-- TOC entry 3295 (class 0 OID 0)
-- Dependencies: 309
-- Name: COLUMN rozmowa_bufor.il_przek; Type: COMMENT; Schema: public; Owner: rm
--

COMMENT ON COLUMN rozmowa_bufor.il_przek IS 'Ilosc przekierowan';


--
-- TOC entry 3296 (class 0 OID 0)
-- Dependencies: 309
-- Name: COLUMN rozmowa_bufor.rodzaj_id; Type: COMMENT; Schema: public; Owner: rm
--

COMMENT ON COLUMN rozmowa_bufor.rodzaj_id IS '''c'' - callId''i'' - invokeId';


--
-- TOC entry 310 (class 1259 OID 9804860)
-- Name: rozmowa_log; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE rozmowa_log (
    callid integer,
    calling character varying NOT NULL,
    called character varying,
    czas_wejscia timestamp without time zone DEFAULT now() NOT NULL,
    czas_rozpoczecia timestamp without time zone,
    czas_rozlaczenia timestamp without time zone,
    rozm_wej boolean,
    uzytkownik_id integer,
    kontakt_do_kontrahenta_id bigint
);


ALTER TABLE rozmowa_log OWNER TO rm;

--
-- TOC entry 311 (class 1259 OID 9804867)
-- Name: samochod_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE samochod_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE samochod_id_seq OWNER TO rm;

--
-- TOC entry 3297 (class 0 OID 0)
-- Dependencies: 311
-- Name: samochod_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE samochod_id_seq OWNED BY samochod.id;


--
-- TOC entry 312 (class 1259 OID 9804869)
-- Name: samochod_id_seq_OLD_USUN; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE "samochod_id_seq_OLD_USUN"
    START WITH 10000
    INCREMENT BY 1
    MINVALUE 10000
    NO MAXVALUE
    CACHE 1;


ALTER TABLE "samochod_id_seq_OLD_USUN" OWNER TO rm;

--
-- TOC entry 313 (class 1259 OID 9804871)
-- Name: sesja_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE sesja_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE sesja_id_seq OWNER TO rm;

--
-- TOC entry 314 (class 1259 OID 9804873)
-- Name: sesja; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE sesja (
    id bigint DEFAULT nextval('sesja_id_seq'::regclass) NOT NULL,
    uzytkownik_login character varying NOT NULL
);


ALTER TABLE sesja OWNER TO rm;

--
-- TOC entry 315 (class 1259 OID 9804880)
-- Name: sl_adres; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW sl_adres AS
 SELECT zlec_adresy.id,
    zlecenie_trp.nr_zlec_naszego,
    zlec_adresy.zal_rozl,
    zlec_adresy.kolejnosc_dojazdu AS kolejn,
    zlec_adresy.zrealizowane,
    (zlec_adresy.klient_start_data + COALESCE(zlec_adresy.klient_start_godz, '00:00:00'::time without time zone)) AS klient_start,
    (zlec_adresy.przew_start_data + COALESCE(zlec_adresy.przew_start_godz, '00:00:00'::time without time zone)) AS przew_start,
    (zlec_adresy.klient_end_data + COALESCE(zlec_adresy.klient_end_godz, '00:00:00'::time without time zone)) AS klient_end,
    (zlec_adresy.przew_end_data + COALESCE(zlec_adresy.przew_end_godz, '00:00:00'::time without time zone)) AS przew_end,
    adres.nazwa_firmy_pelna,
    miasto.nazwa AS miasto,
    miasto_kod_poczt_1.kod_poczt_1_id AS kod,
    adres.kod_2,
    adres.ulica,
    adres.nr_domu,
    adres.nr_lokalu,
    adres.x,
    adres.y
   FROM ((((((zlec_adresy
     LEFT JOIN zlecenie_trp ON ((zlecenie_trp.id_zlec = zlec_adresy.id_zlec)))
     LEFT JOIN miejsce_zal_rozl ON ((miejsce_zal_rozl.id_miejsce = zlec_adresy.miejsce_zal_rozl_id)))
     LEFT JOIN ( SELECT kontrahent.id,
            kontrahent.id_adres_siedz
           FROM kontrahent) ktrh ON ((ktrh.id = miejsce_zal_rozl.id_kontrah)))
     LEFT JOIN adres ON ((ktrh.id_adres_siedz = adres.id)))
     LEFT JOIN miasto_kod_poczt_1 ON ((adres.id_miasto_kod1 = miasto_kod_poczt_1.id)))
     LEFT JOIN miasto ON ((miasto_kod_poczt_1.miasto_id = miasto.id)));


ALTER TABLE sl_adres OWNER TO rm;

--
-- TOC entry 316 (class 1259 OID 9804885)
-- Name: zestaw; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zestaw (
    id integer NOT NULL,
    skasowano boolean DEFAULT false NOT NULL,
    przewoz_id integer,
    kierowca_id integer,
    sam_nr_rej character varying,
    nacz_nr_rej character varying,
    CONSTRAINT zestaw_chk CHECK ((((NOT (kierowca_id IS NULL)) AND (NOT (sam_nr_rej IS NULL))) OR ((NOT (kierowca_id IS NULL)) AND (NOT (nacz_nr_rej IS NULL))) OR ((NOT (nacz_nr_rej IS NULL)) AND (NOT (sam_nr_rej IS NULL)))))
);


ALTER TABLE zestaw OWNER TO rm;

--
-- TOC entry 317 (class 1259 OID 9804893)
-- Name: sl_kierowca; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW sl_kierowca AS
 SELECT samochod.id AS samochod_id,
    kontakt_do_kontrahenta.telefon,
    kierowca.imie,
    kierowca.nazwisko
   FROM (((zestaw
     LEFT JOIN kontakt_do_kontrahenta ON ((kontakt_do_kontrahenta.kierowca_id = zestaw.kierowca_id)))
     LEFT JOIN kierowca ON ((kierowca.id = zestaw.kierowca_id)))
     LEFT JOIN samochod ON (((samochod.sam_nr_rej)::text = (zestaw.sam_nr_rej)::text)))
  WHERE ((NOT (zestaw.kierowca_id IS NULL)) AND (NOT (kontakt_do_kontrahenta.telefon IS NULL)));


ALTER TABLE sl_kierowca OWNER TO rm;

--
-- TOC entry 318 (class 1259 OID 9804898)
-- Name: zlec_promy; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlec_promy (
    id_zlec_trp integer NOT NULL,
    id_zlec_prm integer NOT NULL
);


ALTER TABLE zlec_promy OWNER TO rm;

--
-- TOC entry 319 (class 1259 OID 9804901)
-- Name: zlecenie_prm; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlecenie_prm (
    id_zlec integer NOT NULL,
    faktura_armatora character varying,
    faktura_nasza integer,
    wlasc_samochodu integer,
    sam_dlugosc smallint,
    licz_kierowcow smallint,
    prom_trasa smallint,
    data_godz_wypl timestamp without time zone,
    nr_prm_naszego integer NOT NULL
);


ALTER TABLE zlecenie_prm OWNER TO rm;

--
-- TOC entry 320 (class 1259 OID 9804907)
-- Name: sl_prom_zlecenie; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW sl_prom_zlecenie AS
 SELECT zlecenie_trp.nr_zlec_naszego,
    prom_trasa.armator,
    prom_trasa.port_wyplyniecia,
    prom_trasa.port_docelowy,
    zlecenie_prm.data_godz_wypl
   FROM (((zlec_promy
     LEFT JOIN zlecenie_trp ON ((zlec_promy.id_zlec_trp = zlecenie_trp.id_zlec)))
     LEFT JOIN zlecenie_prm ON ((zlec_promy.id_zlec_prm = zlecenie_prm.id_zlec)))
     LEFT JOIN prom_trasa ON ((zlecenie_prm.prom_trasa = prom_trasa.id)))
  ORDER BY zlecenie_prm.data_godz_wypl;


ALTER TABLE sl_prom_zlecenie OWNER TO rm;

--
-- TOC entry 321 (class 1259 OID 9804912)
-- Name: sl_samochod; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW sl_samochod AS
 SELECT samochod.id AS samochod_id,
    samochod.sam_nr_rej,
    zestaw.nacz_nr_rej,
    ktr.id AS przewoznik_id,
    ktr.nazwa_skrocona AS przewoznik
   FROM ((samochod
     LEFT JOIN ( SELECT kontrahent.id,
            kontrahent.nazwa_skrocona
           FROM kontrahent) ktr ON ((ktr.id = samochod.przewoz_id)))
     LEFT JOIN zestaw ON (((zestaw.sam_nr_rej)::text = (samochod.sam_nr_rej)::text)));


ALTER TABLE sl_samochod OWNER TO rm;

--
-- TOC entry 322 (class 1259 OID 9804917)
-- Name: sl_zlecenie; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW sl_zlecenie AS
 SELECT zlecenie_trp.id_zlec,
    zlecenie_trp.nr_zlec_naszego,
    zlecenie_trp.ladunek,
    zlecenie_trp.typ_nacz,
    zlecenie_trp.nr_referencyjny,
    zlecenie.uwagi_spec,
    zlecenie_monitorowane.status,
    klienci.id AS klient_id,
    klienci.nazwa_skrocona AS klient,
    przewoznicy.nazwa_skrocona AS przewoznik,
    zlecenie.kli_zlec_nr,
    zlecenie.kli_cena,
    zlecenie.kli_wal,
    sped_klient.login AS sped_kli,
    sped_przew.login AS sped_auto,
    samochod.id AS samochod_id,
    samochod.sam_nr_rej,
    zalad.klient_end_data AS zal_kli_end_data,
    zalad.klient_end_godz AS zal_kli_end_godz,
    zalad.przew_end_data AS zal_prz_end_data,
    zalad.przew_end_godz AS zal_prz_end_godz,
    zalad.kod_1 AS zal_kod_poczt,
    zalad.miasto AS zal_miasto,
    ( SELECT count(*) AS zal_liczba_miejsc
           FROM ( SELECT sl_adres.id,
                    sl_adres.nr_zlec_naszego,
                    sl_adres.zal_rozl,
                    sl_adres.kolejn,
                    sl_adres.zrealizowane,
                    sl_adres.klient_start,
                    sl_adres.przew_start,
                    sl_adres.klient_end,
                    sl_adres.przew_end,
                    sl_adres.nazwa_firmy_pelna,
                    sl_adres.miasto,
                    sl_adres.kod,
                    sl_adres.kod_2,
                    sl_adres.ulica,
                    sl_adres.nr_domu,
                    sl_adres.nr_lokalu,
                    sl_adres.x,
                    sl_adres.y
                   FROM sl_adres
                  WHERE ((sl_adres.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego) AND ((sl_adres.zal_rozl)::text = 'zaladunek'::text))) n_zal) AS zal_liczba_miejsc,
    rozlad.klient_end_data AS rozl_kli_end_data,
    rozlad.klient_end_godz AS rozl_kli_end_godz,
    rozlad.przew_end_data AS rozl_prz_end_data,
    rozlad.przew_end_godz AS rozl_prz_end_godz,
    rozlad.kod_1 AS rozl_kod_poczt,
    rozlad.miasto AS rozl_miasto,
    ( SELECT count(*) AS rozl_liczba_miejsc
           FROM ( SELECT sl_adres.id,
                    sl_adres.nr_zlec_naszego,
                    sl_adres.zal_rozl,
                    sl_adres.kolejn,
                    sl_adres.zrealizowane,
                    sl_adres.klient_start,
                    sl_adres.przew_start,
                    sl_adres.klient_end,
                    sl_adres.przew_end,
                    sl_adres.nazwa_firmy_pelna,
                    sl_adres.miasto,
                    sl_adres.kod,
                    sl_adres.kod_2,
                    sl_adres.ulica,
                    sl_adres.nr_domu,
                    sl_adres.nr_lokalu,
                    sl_adres.x,
                    sl_adres.y
                   FROM sl_adres
                  WHERE ((sl_adres.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego) AND ((sl_adres.zal_rozl)::text = 'rozladunek'::text))) n_zal) AS rozl_liczba_miejsc,
    nastepne_miejsce.klient_end_data AS next_kli_end_data,
    nastepne_miejsce.klient_end_godz AS next_kli_end_godz,
    nastepne_miejsce.przew_end_data AS next_przew_end_data,
    nastepne_miejsce.przew_end_godz AS next_przew_end_godz
   FROM ((((((((((zlecenie
     LEFT JOIN zlecenie_trp ON ((zlecenie_trp.id_zlec = zlecenie.id)))
     LEFT JOIN smartloc.zlecenie_monitorowane ON ((zlecenie_monitorowane.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego)))
     LEFT JOIN ( SELECT kontrahent.id,
            kontrahent.nazwa_skrocona
           FROM kontrahent) klienci ON ((klienci.id = zlecenie.klient_id)))
     LEFT JOIN ( SELECT kontrahent.id,
            kontrahent.nazwa_skrocona
           FROM kontrahent) przewoznicy ON ((przewoznicy.id = zlecenie.przewoznik_id)))
     LEFT JOIN ( SELECT adr_zaladunek.nr_zlec_naszego,
            adr_zaladunek.kolejnosc_dojazdu,
            adr_zaladunek.zrealizowane,
            adr_zaladunek.klient_start_data,
            adr_zaladunek.klient_start_godz,
            adr_zaladunek.klient_end_data,
            adr_zaladunek.klient_end_godz,
            adr_zaladunek.przew_start_data,
            adr_zaladunek.przew_start_godz,
            adr_zaladunek.przew_end_data,
            adr_zaladunek.przew_end_godz,
            adr_zaladunek.nazwa_firmy,
            adr_zaladunek.kod_1,
            adr_zaladunek.miasto
           FROM adr_zaladunek
          WHERE (adr_zaladunek.kolejnosc_dojazdu = 1)) zalad ON ((zalad.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego)))
     LEFT JOIN ( SELECT adr_rozladunek.nr_zlec_naszego,
            adr_rozladunek.kolejnosc_dojazdu,
            adr_rozladunek.zrealizowane,
            adr_rozladunek.klient_start_data,
            adr_rozladunek.klient_start_godz,
            adr_rozladunek.klient_end_data,
            adr_rozladunek.klient_end_godz,
            adr_rozladunek.przew_start_data,
            adr_rozladunek.przew_start_godz,
            adr_rozladunek.przew_end_data,
            adr_rozladunek.przew_end_godz,
            adr_rozladunek.nazwa_firmy,
            adr_rozladunek.kod_1,
            adr_rozladunek.miasto
           FROM adr_rozladunek
          WHERE (adr_rozladunek.kolejnosc_dojazdu = 1)) rozlad ON ((rozlad.nr_zlec_naszego = zlecenie_trp.nr_zlec_naszego)))
     LEFT JOIN ( SELECT zlec_adresy.id_zlec,
            zlec_adresy.zal_rozl,
            zlec_adresy.kolejnosc_dojazdu,
            zlec_adresy.klient_end_data,
            zlec_adresy.klient_end_godz,
            zlec_adresy.przew_end_data,
            zlec_adresy.przew_end_godz
           FROM zlec_adresy
          WHERE (zlec_adresy.zrealizowane = false)
          ORDER BY zlec_adresy.zal_rozl, zlec_adresy.kolejnosc_dojazdu
         LIMIT 1) nastepne_miejsce ON ((nastepne_miejsce.id_zlec = zlecenie_trp.id_zlec)))
     LEFT JOIN samochod ON (((samochod.sam_nr_rej)::text = (zlecenie.sam_nr_rej)::text)))
     LEFT JOIN ( SELECT uzytkownik.id,
            uzytkownik.login
           FROM uzytkownik) sped_przew ON ((zlecenie.sped_auto = sped_przew.id)))
     LEFT JOIN ( SELECT uzytkownik.id,
            uzytkownik.login
           FROM uzytkownik) sped_klient ON ((zlecenie.sped_kli = sped_klient.id)))
  WHERE ((zlecenie.zlec_typ)::text = 'trp'::text)
  ORDER BY zlecenie_trp.nr_zlec_naszego;


ALTER TABLE sl_zlecenie OWNER TO rm;

SET search_path = smartloc, pg_catalog;

--
-- TOC entry 323 (class 1259 OID 9804922)
-- Name: pozycja; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE pozycja (
    id integer NOT NULL,
    samochod_id integer NOT NULL,
    x numeric(9,6),
    y numeric(9,6),
    c integer NOT NULL
);


ALTER TABLE pozycja OWNER TO rm;

--
-- TOC entry 324 (class 1259 OID 9804925)
-- Name: telefon_monitorowany; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE telefon_monitorowany (
    telefon character varying NOT NULL,
    apk_aktywna public.status_apk_mobilnej DEFAULT 'brak_telefonu'::public.status_apk_mobilnej,
    liczba_sms_aktyw integer,
    czas_ost_sms_aktyw integer,
    czas_wylaczenia timestamp without time zone DEFAULT '1970-01-01 00:00:00'::timestamp without time zone,
    firebase_id character varying,
    cron_sms boolean DEFAULT false NOT NULL,
    jezyk smallint DEFAULT 1 NOT NULL,
    haslo_http character varying
);


ALTER TABLE telefon_monitorowany OWNER TO rm;

--
-- TOC entry 325 (class 1259 OID 9804935)
-- Name: wiadomosc; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE wiadomosc (
    id integer NOT NULL,
    samochod_id integer,
    od_kierowcy smallint NOT NULL,
    nadawca character varying NOT NULL,
    n_poz integer,
    o_poz integer,
    c_poz integer,
    tresc character varying,
    zdjecie integer,
    sent_via_sms boolean DEFAULT false NOT NULL,
    telefon character varying NOT NULL
);


ALTER TABLE wiadomosc OWNER TO rm;

SET search_path = public, pg_catalog;

--
-- TOC entry 326 (class 1259 OID 9804942)
-- Name: sl_samochod_zlecenie; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW sl_samochod_zlecenie AS
 SELECT ost_poz.c AS ost_odpyt,
    sl_zlecenie.nr_zlec_naszego,
    sl_zlecenie.klient_id,
    sl_zlecenie.klient,
    sl_zlecenie.kli_zlec_nr AS nr_zlec_klienta,
    samoch.przewoznik_id,
    samoch.przewoznik,
    concat_ws(' '::text, samoch.imie, samoch.nazwisko) AS kierowca,
    samoch.sam_nr_rej,
    samoch.nacz_nr_rej,
    concat_ws(' '::text, sl_zlecenie.sped_kli, sl_zlecenie.sped_auto) AS spedytorzy,
    (EXISTS ( SELECT wiadomosc.id,
            wiadomosc.samochod_id,
            wiadomosc.od_kierowcy,
            wiadomosc.nadawca,
            wiadomosc.n_poz,
            wiadomosc.o_poz,
            wiadomosc.c_poz,
            wiadomosc.tresc,
            wiadomosc.zdjecie,
            wiadomosc.sent_via_sms,
            wiadomosc.telefon
           FROM smartloc.wiadomosc
          WHERE ((wiadomosc.samochod_id = samoch.samochod_id) AND (wiadomosc.od_kierowcy = 0) AND (wiadomosc.c_poz IS NULL)))) AS nowa_wiadom,
    telefon_monitorowany.apk_aktywna AS tel_aktywny,
    zlecenie_monitorowane.status,
    (NOT (EXISTS ( SELECT zlec_adresy.id,
            zlec_adresy.id_zlec,
            zlec_adresy.zal_rozl,
            zlec_adresy.kolejnosc_dojazdu,
            zlec_adresy.zrealizowane,
            zlec_adresy.miejsce_zal_rozl_id,
            zlec_adresy.klient_start_data,
            zlec_adresy.klient_start_godz,
            zlec_adresy.klient_end_data,
            zlec_adresy.klient_end_godz,
            zlec_adresy.przew_start_data,
            zlec_adresy.przew_start_godz,
            zlec_adresy.przew_end_data,
            zlec_adresy.przew_end_godz,
            zlec_adresy.uwagi
           FROM zlec_adresy
          WHERE ((sl_zlecenie.id_zlec = zlec_adresy.id_zlec) AND (zlec_adresy.zrealizowane = false))))) AS zrealizowane,
    adr_zalad.klient_end_data AS klient_zal_data,
    adr_zalad.klient_end_godz AS klient_zal_godz,
    adr_rozlad.klient_end_data AS klient_rozl_data,
    adr_rozlad.klient_end_godz AS klient_rozl_godz,
    adr_zalad.przew_end_data AS przew_zal_data,
    adr_zalad.przew_end_godz AS przew_zal_godz,
    adr_rozlad.przew_end_data AS przew_rozl_data,
    adr_rozlad.przew_end_godz AS przew_rozl_godz,
    ost_poz.x AS ost_poz_x,
    ost_poz.y AS ost_poz_y,
    ost_poz.c AS ost_poz_c,
    zlecenie_monitorowane.czas_dojazdu
   FROM ((((((( SELECT sam.samochod_id,
            sam.telefon,
            sam.imie,
            sam.nazwisko,
            sam.sam_nr_rej,
            sam.nacz_nr_rej,
            sam.przewoznik_id,
            sam.przewoznik
           FROM ( SELECT sl_kierowca.samochod_id,
                    sl_kierowca.telefon,
                    sl_kierowca.imie,
                    sl_kierowca.nazwisko,
                    sl_samochod.sam_nr_rej,
                    sl_samochod.nacz_nr_rej,
                    sl_samochod.przewoznik_id,
                    sl_samochod.przewoznik
                   FROM (sl_kierowca
                     LEFT JOIN sl_samochod ON ((sl_kierowca.samochod_id = sl_samochod.samochod_id)))) sam
          WHERE (sam.telefon IS NOT NULL)) samoch
     LEFT JOIN ( SELECT a.id,
            a.samochod_id,
            a.x,
            a.y,
            a.c,
            b.sam_id,
            b.max_c
           FROM (smartloc.pozycja a
             JOIN ( SELECT pozycja.samochod_id AS sam_id,
                    max(pozycja.c) AS max_c
                   FROM smartloc.pozycja
                  WHERE ((pozycja.x IS NOT NULL) AND (pozycja.y IS NOT NULL))
                  GROUP BY pozycja.samochod_id) b ON (((a.samochod_id = b.sam_id) AND (a.c = b.max_c))))) ost_poz ON ((ost_poz.sam_id = samoch.samochod_id)))
     LEFT JOIN smartloc.telefon_monitorowany ON (((telefon_monitorowany.telefon)::text = (samoch.telefon)::text)))
     LEFT JOIN sl_zlecenie ON ((sl_zlecenie.samochod_id = samoch.samochod_id)))
     LEFT JOIN smartloc.zlecenie_monitorowane ON ((zlecenie_monitorowane.nr_zlec_naszego = sl_zlecenie.nr_zlec_naszego)))
     LEFT JOIN ( SELECT adr_zaladunek.nr_zlec_naszego,
            adr_zaladunek.klient_end_data,
            adr_zaladunek.klient_end_godz,
            adr_zaladunek.przew_end_data,
            adr_zaladunek.przew_end_godz
           FROM adr_zaladunek
          WHERE (adr_zaladunek.kolejnosc_dojazdu = 1)) adr_zalad ON ((adr_zalad.nr_zlec_naszego = sl_zlecenie.nr_zlec_naszego)))
     LEFT JOIN ( SELECT adr_rozladunek.nr_zlec_naszego,
            adr_rozladunek.klient_end_data,
            adr_rozladunek.klient_end_godz,
            adr_rozladunek.przew_end_data,
            adr_rozladunek.przew_end_godz
           FROM adr_rozladunek
          WHERE (adr_rozladunek.kolejnosc_dojazdu = 1)) adr_rozlad ON ((adr_rozlad.nr_zlec_naszego = sl_zlecenie.nr_zlec_naszego)))
  ORDER BY sl_zlecenie.nr_zlec_naszego;


ALTER TABLE sl_samochod_zlecenie OWNER TO rm;

--
-- TOC entry 327 (class 1259 OID 9804947)
-- Name: sl_telefon; Type: VIEW; Schema: public; Owner: rm
--

CREATE VIEW sl_telefon AS
 SELECT kontakt_do_kontrahenta.telefon
   FROM kontakt_do_kontrahenta
  WHERE (NOT (kontakt_do_kontrahenta.kierowca_id IS NULL));


ALTER TABLE sl_telefon OWNER TO rm;

--
-- TOC entry 328 (class 1259 OID 9804951)
-- Name: tmp_poz; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE tmp_poz (
    id integer,
    c integer,
    n bigint,
    mx integer
);


ALTER TABLE tmp_poz OWNER TO rm;

--
-- TOC entry 329 (class 1259 OID 9804954)
-- Name: typ_auta_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE typ_auta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE typ_auta_id_seq OWNER TO rm;

--
-- TOC entry 330 (class 1259 OID 9804956)
-- Name: typ_auta; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE typ_auta (
    id integer DEFAULT nextval('typ_auta_id_seq'::regclass) NOT NULL,
    poz_porz integer NOT NULL,
    nazwa character varying
);


ALTER TABLE typ_auta OWNER TO rm;

--
-- TOC entry 331 (class 1259 OID 9804963)
-- Name: urzadzenie; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE urzadzenie (
    id character varying(255) NOT NULL,
    ip_stacji character varying(255)
);


ALTER TABLE urzadzenie OWNER TO rm;

--
-- TOC entry 332 (class 1259 OID 9804969)
-- Name: waluta; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE waluta (
    waluta_skrot character varying NOT NULL,
    kurs_dzis numeric(6,4)
);


ALTER TABLE waluta OWNER TO rm;

--
-- TOC entry 333 (class 1259 OID 9804975)
-- Name: wynik; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE wynik (
    currval bigint
);


ALTER TABLE wynik OWNER TO rm;

--
-- TOC entry 334 (class 1259 OID 9804978)
-- Name: zestaw_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE zestaw_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE zestaw_id_seq OWNER TO rm;

--
-- TOC entry 3307 (class 0 OID 0)
-- Dependencies: 334
-- Name: zestaw_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE zestaw_id_seq OWNED BY zestaw.id;


--
-- TOC entry 335 (class 1259 OID 9804980)
-- Name: zlec_adresy_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE zlec_adresy_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE zlec_adresy_id_seq OWNER TO rm;

--
-- TOC entry 3308 (class 0 OID 0)
-- Dependencies: 335
-- Name: zlec_adresy_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE zlec_adresy_id_seq OWNED BY zlec_adresy.id;


--
-- TOC entry 336 (class 1259 OID 9804982)
-- Name: zlec_sggl; Type: TABLE; Schema: public; Owner: rm
--

CREATE TABLE zlec_sggl (
    id_zlec integer NOT NULL,
    sggl character(5)
);


ALTER TABLE zlec_sggl OWNER TO rm;

--
-- TOC entry 337 (class 1259 OID 9804985)
-- Name: zlecenie_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE zlecenie_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE zlecenie_id_seq OWNER TO rm;

--
-- TOC entry 3309 (class 0 OID 0)
-- Dependencies: 337
-- Name: zlecenie_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE zlecenie_id_seq OWNED BY zlecenie.id;


--
-- TOC entry 338 (class 1259 OID 9804987)
-- Name: zlecenie_trp_id_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE zlecenie_trp_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 2147483647
    CACHE 1;


ALTER TABLE zlecenie_trp_id_seq OWNER TO rm;

--
-- TOC entry 339 (class 1259 OID 9804989)
-- Name: zlecenie_trp_zlec_nr_seq; Type: SEQUENCE; Schema: public; Owner: rm
--

CREATE SEQUENCE zlecenie_trp_zlec_nr_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE zlecenie_trp_zlec_nr_seq OWNER TO rm;

--
-- TOC entry 3310 (class 0 OID 0)
-- Dependencies: 339
-- Name: zlecenie_trp_zlec_nr_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rm
--

ALTER SEQUENCE zlecenie_trp_zlec_nr_seq OWNED BY zlecenie_trp.nr_zlec_naszego;


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 340 (class 1259 OID 9804991)
-- Name: geofencing; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE geofencing (
    id integer NOT NULL,
    zlec_nr integer NOT NULL,
    x real NOT NULL,
    y real NOT NULL,
    promien integer NOT NULL
);


ALTER TABLE geofencing OWNER TO rm;

--
-- TOC entry 341 (class 1259 OID 9804994)
-- Name: geofencing_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE geofencing_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE geofencing_id_seq OWNER TO rm;

--
-- TOC entry 3312 (class 0 OID 0)
-- Dependencies: 341
-- Name: geofencing_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE geofencing_id_seq OWNED BY geofencing.id;


--
-- TOC entry 342 (class 1259 OID 9804996)
-- Name: grupa; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE grupa (
    id smallint NOT NULL,
    nazwa character varying
);


ALTER TABLE grupa OWNER TO rm;

--
-- TOC entry 343 (class 1259 OID 9805002)
-- Name: grupa_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE grupa_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE grupa_id_seq OWNER TO rm;

--
-- TOC entry 3315 (class 0 OID 0)
-- Dependencies: 343
-- Name: grupa_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE grupa_id_seq OWNED BY grupa.id;


--
-- TOC entry 344 (class 1259 OID 9805004)
-- Name: grupa_uprawnienie; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE grupa_uprawnienie (
    grupa_id smallint NOT NULL,
    uprawnienie_id smallint NOT NULL
);


ALTER TABLE grupa_uprawnienie OWNER TO rm;

--
-- TOC entry 345 (class 1259 OID 9805007)
-- Name: kolor_motyw; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE kolor_motyw (
    id integer NOT NULL,
    nazwa character varying NOT NULL,
    zablokowany boolean DEFAULT false,
    jest_ok__back_good character varying NOT NULL,
    ostrzez__back_wrng character varying NOT NULL,
    alarm__back_alrm character varying NOT NULL,
    nieakt__back_mute character varying NOT NULL,
    nieakt__text_mute character varying NOT NULL,
    przyc__back_idle character varying NOT NULL,
    przyc__text_idle character varying NOT NULL,
    przyc__back_hovr character varying NOT NULL,
    przyc__text_hovr character varying NOT NULL,
    przyc__back_actv character varying NOT NULL,
    przyc__text_actv character varying NOT NULL,
    szyba__back_alla character varying NOT NULL,
    okno__back_alla character varying NOT NULL,
    dialog__back_alla character varying NOT NULL,
    sam__back_idle character varying NOT NULL,
    sam__back_hovr character varying NOT NULL,
    sam__back_mrkd character varying NOT NULL,
    sam__back_chkb character varying NOT NULL,
    wiad_prz__back_hovr character varying NOT NULL,
    wiad_prz__back_idle character varying NOT NULL,
    wiad_prz__back_mrkd character varying NOT NULL,
    wiad_wych__back_hovr character varying NOT NULL,
    wiad_wych__back_idle character varying NOT NULL,
    wiad_wych__back_mrkd character varying NOT NULL,
    zdj_duze__back character varying NOT NULL,
    bord_okno__colr_alla character varying NOT NULL,
    bord_tab__colr_alla character varying NOT NULL,
    bord_tab__pixel_alla character varying NOT NULL,
    bord_cienki__pixel_alla character varying NOT NULL,
    bord_gruby__pixel_alla character varying NOT NULL
);


ALTER TABLE kolor_motyw OWNER TO rm;

--
-- TOC entry 346 (class 1259 OID 9805014)
-- Name: kolor_motyw_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE kolor_motyw_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE kolor_motyw_id_seq OWNER TO rm;

--
-- TOC entry 3319 (class 0 OID 0)
-- Dependencies: 346
-- Name: kolor_motyw_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE kolor_motyw_id_seq OWNED BY kolor_motyw.id;


--
-- TOC entry 347 (class 1259 OID 9805016)
-- Name: pozycja_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE pozycja_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE pozycja_id_seq OWNER TO rm;

--
-- TOC entry 3321 (class 0 OID 0)
-- Dependencies: 347
-- Name: pozycja_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE pozycja_id_seq OWNED BY pozycja.id;


--
-- TOC entry 348 (class 1259 OID 9805018)
-- Name: sms_braki; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE sms_braki (
    id integer NOT NULL,
    telefon character varying NOT NULL,
    czas_nadania integer NOT NULL,
    nr_czesci smallint NOT NULL,
    n_powtorek smallint
);


ALTER TABLE sms_braki OWNER TO rm;

--
-- TOC entry 349 (class 1259 OID 9805024)
-- Name: sms_braki_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE sms_braki_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE sms_braki_id_seq OWNER TO rm;

--
-- TOC entry 3324 (class 0 OID 0)
-- Dependencies: 349
-- Name: sms_braki_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE sms_braki_id_seq OWNED BY sms_braki.id;


--
-- TOC entry 350 (class 1259 OID 9805026)
-- Name: uprawnienie; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE uprawnienie (
    id smallint NOT NULL,
    opis character varying
);


ALTER TABLE uprawnienie OWNER TO rm;

--
-- TOC entry 351 (class 1259 OID 9805032)
-- Name: uprawnienie_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE uprawnienie_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE uprawnienie_id_seq OWNER TO rm;

--
-- TOC entry 3327 (class 0 OID 0)
-- Dependencies: 351
-- Name: uprawnienie_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE uprawnienie_id_seq OWNED BY uprawnienie.id;


--
-- TOC entry 352 (class 1259 OID 9805034)
-- Name: uzytkownik; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE uzytkownik (
    id smallint NOT NULL,
    imie character varying NOT NULL,
    nazwisko character varying NOT NULL,
    firma_id integer NOT NULL,
    login character varying NOT NULL,
    haslo character varying NOT NULL,
    mail character varying NOT NULL,
    grupa_id integer NOT NULL,
    jezyk character(2),
    kolor smallint
);


ALTER TABLE uzytkownik OWNER TO rm;

--
-- TOC entry 353 (class 1259 OID 9805040)
-- Name: uzytkownik_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE uzytkownik_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE uzytkownik_id_seq OWNER TO rm;

--
-- TOC entry 3330 (class 0 OID 0)
-- Dependencies: 353
-- Name: uzytkownik_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE uzytkownik_id_seq OWNED BY uzytkownik.id;


--
-- TOC entry 354 (class 1259 OID 9805042)
-- Name: wiadomosc_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE wiadomosc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE wiadomosc_id_seq OWNER TO rm;

--
-- TOC entry 3332 (class 0 OID 0)
-- Dependencies: 354
-- Name: wiadomosc_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE wiadomosc_id_seq OWNED BY wiadomosc.id;


--
-- TOC entry 355 (class 1259 OID 9805044)
-- Name: zdjecie; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE zdjecie (
    id integer NOT NULL,
    plik character varying,
    nazwa_oryg character varying NOT NULL
);


ALTER TABLE zdjecie OWNER TO rm;

--
-- TOC entry 356 (class 1259 OID 9805050)
-- Name: zdjecie_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE zdjecie_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE zdjecie_id_seq OWNER TO rm;

--
-- TOC entry 3335 (class 0 OID 0)
-- Dependencies: 356
-- Name: zdjecie_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE zdjecie_id_seq OWNED BY zdjecie.id;


--
-- TOC entry 357 (class 1259 OID 9805052)
-- Name: zlecenie_wyslane; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE zlecenie_wyslane (
    id integer NOT NULL,
    wiadomosc_id integer NOT NULL,
    nr_zlec_naszego integer NOT NULL,
    tresc character varying NOT NULL
);


ALTER TABLE zlecenie_wyslane OWNER TO rm;

--
-- TOC entry 358 (class 1259 OID 9805058)
-- Name: zlecenie_wyslane_id_seq; Type: SEQUENCE; Schema: smartloc; Owner: rm
--

CREATE SEQUENCE zlecenie_wyslane_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE zlecenie_wyslane_id_seq OWNER TO rm;

--
-- TOC entry 3338 (class 0 OID 0)
-- Dependencies: 358
-- Name: zlecenie_wyslane_id_seq; Type: SEQUENCE OWNED BY; Schema: smartloc; Owner: rm
--

ALTER SEQUENCE zlecenie_wyslane_id_seq OWNED BY zlecenie_wyslane.id;


--
-- TOC entry 359 (class 1259 OID 9805060)
-- Name: zmienne_globalne; Type: TABLE; Schema: smartloc; Owner: rm
--

CREATE TABLE zmienne_globalne (
    firebase_key character varying NOT NULL,
    max_wielk_zdjecia integer NOT NULL,
    cron_net_max smallint NOT NULL,
    cron_sms_max smallint NOT NULL,
    cron_wait_with_sms smallint DEFAULT 240 NOT NULL,
    folder_zdjec character varying NOT NULL,
    url_instalacji_apk character varying NOT NULL,
    czas_na_nowe_haslo integer NOT NULL
);


ALTER TABLE zmienne_globalne OWNER TO rm;

SET search_path = public, pg_catalog;

--
-- TOC entry 2696 (class 2604 OID 10307552)
-- Name: dostawca_biala_lista id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY dostawca_biala_lista ALTER COLUMN id SET DEFAULT nextval('dostawca_biala_lista_id_seq'::regclass);


--
-- TOC entry 2697 (class 2604 OID 10307553)
-- Name: email_adres id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres ALTER COLUMN id SET DEFAULT nextval('email_adres_id_seq'::regclass);


--
-- TOC entry 2698 (class 2604 OID 10307554)
-- Name: email_wysl id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_wysl ALTER COLUMN id SET DEFAULT nextval('email_wysl_id_seq'::regclass);


--
-- TOC entry 2699 (class 2604 OID 10307555)
-- Name: email_wysl_zlec id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_wysl_zlec ALTER COLUMN id SET DEFAULT nextval('email_wysl_zlec_id_seq'::regclass);


--
-- TOC entry 2700 (class 2604 OID 10307556)
-- Name: enm_email_typ id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_email_typ ALTER COLUMN id SET DEFAULT nextval('enm_email_typ_id_seq'::regclass);


--
-- TOC entry 2701 (class 2604 OID 10307557)
-- Name: enm_miejsce_zlecenia id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_miejsce_zlecenia ALTER COLUMN id SET DEFAULT nextval('enm_miejsce_zlecenia_id_seq'::regclass);


--
-- TOC entry 2702 (class 2604 OID 10307558)
-- Name: enm_nasz_bank_konto id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_nasz_bank_konto ALTER COLUMN id SET DEFAULT nextval('enm_nasz_bank_konto_id_seq'::regclass);


--
-- TOC entry 2703 (class 2604 OID 10307559)
-- Name: enm_status_apk_mobilnej id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_status_apk_mobilnej ALTER COLUMN id SET DEFAULT nextval('enm_status_apk_mobilnej_id_seq'::regclass);


--
-- TOC entry 2704 (class 2604 OID 10307560)
-- Name: enm_typ_zlecenia id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_typ_zlecenia ALTER COLUMN id SET DEFAULT nextval('enm_typ_zlecenia_id_seq'::regclass);


--
-- TOC entry 2705 (class 2604 OID 10307561)
-- Name: exc_komp_zoom id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY exc_komp_zoom ALTER COLUMN id SET DEFAULT nextval('exc_komp_zoom_id_seq'::regclass);


--
-- TOC entry 2736 (class 2604 OID 10307562)
-- Name: grupa_uprawnienia id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY grupa_uprawnienia ALTER COLUMN id SET DEFAULT nextval('grupa_uprawnienia_id_seq'::regclass);


--
-- TOC entry 2692 (class 2604 OID 10307563)
-- Name: klient_limit_staly id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient_limit_staly ALTER COLUMN id SET DEFAULT nextval('akcept_limit_staly_id_seq'::regclass);


--
-- TOC entry 2693 (class 2604 OID 10307564)
-- Name: klient_limit_tymcz id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient_limit_tymcz ALTER COLUMN id SET DEFAULT nextval('akcept_limit_tymcz_id_seq'::regclass);


--
-- TOC entry 2685 (class 2604 OID 10307565)
-- Name: miasto_kod_poczt_1 id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miasto_kod_poczt_1 ALTER COLUMN id SET DEFAULT nextval('miasto_kod_pocztowy1_id_seq'::regclass);


--
-- TOC entry 2754 (class 2604 OID 10307566)
-- Name: prom_trasa id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY prom_trasa ALTER COLUMN id SET DEFAULT nextval('prom_trasa_id_seq'::regclass);


--
-- TOC entry 2706 (class 2604 OID 10307567)
-- Name: przewoznik_lic_kraj id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_kraj ALTER COLUMN id SET DEFAULT nextval('przewoznik_lic_kraj_id_seq'::regclass);


--
-- TOC entry 2707 (class 2604 OID 10307568)
-- Name: przewoznik_lic_maluch id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_maluch ALTER COLUMN id SET DEFAULT nextval('przewoznik_lic_maluch_id_seq'::regclass);


--
-- TOC entry 2708 (class 2604 OID 10307569)
-- Name: przewoznik_lic_mnar id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_mnar ALTER COLUMN id SET DEFAULT nextval('przewoznik_lic_mnar_id_seq'::regclass);


--
-- TOC entry 2711 (class 2604 OID 10307570)
-- Name: przewoznik_polisa_oc id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_polisa_oc ALTER COLUMN id SET DEFAULT nextval('przewoznik_polisa_oc_id_seq'::regclass);


--
-- TOC entry 2713 (class 2604 OID 10307571)
-- Name: samochod id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY samochod ALTER COLUMN id SET DEFAULT nextval('samochod_id_seq'::regclass);


--
-- TOC entry 2763 (class 2604 OID 10307572)
-- Name: zestaw id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw ALTER COLUMN id SET DEFAULT nextval('zestaw_id_seq'::regclass);


--
-- TOC entry 2690 (class 2604 OID 10307573)
-- Name: zlec_adresy id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_adresy ALTER COLUMN id SET DEFAULT nextval('zlec_adresy_id_seq'::regclass);


--
-- TOC entry 2718 (class 2604 OID 10307574)
-- Name: zlecenie id; Type: DEFAULT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie ALTER COLUMN id SET DEFAULT nextval('zlecenie_id_seq'::regclass);


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 2773 (class 2604 OID 10307575)
-- Name: geofencing id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY geofencing ALTER COLUMN id SET DEFAULT nextval('geofencing_id_seq'::regclass);


--
-- TOC entry 2774 (class 2604 OID 10307576)
-- Name: grupa id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY grupa ALTER COLUMN id SET DEFAULT nextval('grupa_id_seq'::regclass);


--
-- TOC entry 2776 (class 2604 OID 10307577)
-- Name: kolor_motyw id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY kolor_motyw ALTER COLUMN id SET DEFAULT nextval('kolor_motyw_id_seq'::regclass);


--
-- TOC entry 2765 (class 2604 OID 10307578)
-- Name: pozycja id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY pozycja ALTER COLUMN id SET DEFAULT nextval('pozycja_id_seq'::regclass);


--
-- TOC entry 2777 (class 2604 OID 10307579)
-- Name: sms_braki id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY sms_braki ALTER COLUMN id SET DEFAULT nextval('sms_braki_id_seq'::regclass);


--
-- TOC entry 2778 (class 2604 OID 10307580)
-- Name: uprawnienie id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY uprawnienie ALTER COLUMN id SET DEFAULT nextval('uprawnienie_id_seq'::regclass);


--
-- TOC entry 2779 (class 2604 OID 10307581)
-- Name: uzytkownik id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY uzytkownik ALTER COLUMN id SET DEFAULT nextval('uzytkownik_id_seq'::regclass);


--
-- TOC entry 2771 (class 2604 OID 10307582)
-- Name: wiadomosc id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY wiadomosc ALTER COLUMN id SET DEFAULT nextval('wiadomosc_id_seq'::regclass);


--
-- TOC entry 2780 (class 2604 OID 10307583)
-- Name: zdjecie id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY zdjecie ALTER COLUMN id SET DEFAULT nextval('zdjecie_id_seq'::regclass);


--
-- TOC entry 2781 (class 2604 OID 10307584)
-- Name: zlecenie_wyslane id; Type: DEFAULT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY zlecenie_wyslane ALTER COLUMN id SET DEFAULT nextval('zlecenie_wyslane_id_seq'::regclass);


SET search_path = public, pg_catalog;

--
-- TOC entry 2784 (class 2606 OID 9805101)
-- Name: adr adr_adr_nazw_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adr
    ADD CONSTRAINT adr_adr_nazw_key UNIQUE (adr_nazw);


--
-- TOC entry 2786 (class 2606 OID 9805103)
-- Name: adr adr_adr_opis_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adr
    ADD CONSTRAINT adr_adr_opis_key UNIQUE (adr_opis);


--
-- TOC entry 2828 (class 2606 OID 9805105)
-- Name: adr_naczepa adr_naczepa_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adr_naczepa
    ADD CONSTRAINT adr_naczepa_pkey PRIMARY KEY (nacz_nr_rej, adr_id);


--
-- TOC entry 2788 (class 2606 OID 9805107)
-- Name: adr adr_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adr
    ADD CONSTRAINT adr_pkey PRIMARY KEY (id);


--
-- TOC entry 2790 (class 2606 OID 9805109)
-- Name: adr adr_pozycja_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adr
    ADD CONSTRAINT adr_pozycja_key UNIQUE (poz_porz);


--
-- TOC entry 2792 (class 2606 OID 9805111)
-- Name: adres adres_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adres
    ADD CONSTRAINT adres_pkey PRIMARY KEY (id);


--
-- TOC entry 2961 (class 2606 OID 9805113)
-- Name: sesja ak1_sesja; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY sesja
    ADD CONSTRAINT ak1_sesja UNIQUE (uzytkownik_login);


--
-- TOC entry 2899 (class 2606 OID 9805115)
-- Name: zlec_autoryzacja autoryzacja_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_autoryzacja
    ADD CONSTRAINT autoryzacja_pkey PRIMARY KEY (id_zlec);


--
-- TOC entry 2833 (class 2606 OID 9805117)
-- Name: blokada_excel blokada_excel_excel_blokada_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY blokada_excel
    ADD CONSTRAINT blokada_excel_excel_blokada_pkey PRIMARY KEY (plik);


--
-- TOC entry 2830 (class 2606 OID 9805119)
-- Name: blokada blokada_pk; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY blokada
    ADD CONSTRAINT blokada_pk PRIMARY KEY (tablica, klucz_rek);


--
-- TOC entry 2835 (class 2606 OID 9805121)
-- Name: combo_slowniki combo_slowniki_id_item_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY combo_slowniki
    ADD CONSTRAINT combo_slowniki_id_item_key UNIQUE (combo, item_id);


--
-- TOC entry 2837 (class 2606 OID 9805123)
-- Name: combo_slowniki combo_slowniki_poz_porz_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY combo_slowniki
    ADD CONSTRAINT combo_slowniki_poz_porz_key UNIQUE (combo, poz_porz);


--
-- TOC entry 2839 (class 2606 OID 9805125)
-- Name: combo_slowniki combo_slowniki_rodzaj_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY combo_slowniki
    ADD CONSTRAINT combo_slowniki_rodzaj_key UNIQUE (combo, item_tekst);


--
-- TOC entry 2843 (class 2606 OID 9805127)
-- Name: dostawca_biala_lista dostawca_biala_lista_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY dostawca_biala_lista
    ADD CONSTRAINT dostawca_biala_lista_pkey PRIMARY KEY (id);


--
-- TOC entry 2841 (class 2606 OID 9805129)
-- Name: dostawca dostawca_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY dostawca
    ADD CONSTRAINT dostawca_pkey PRIMARY KEY (id);


--
-- TOC entry 2845 (class 2606 OID 9805131)
-- Name: email_adres email_adres_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres
    ADD CONSTRAINT email_adres_pkey PRIMARY KEY (id);


--
-- TOC entry 2857 (class 2606 OID 9805133)
-- Name: email_wysl email_wysl_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_wysl
    ADD CONSTRAINT email_wysl_pkey PRIMARY KEY (id);


--
-- TOC entry 2859 (class 2606 OID 9805135)
-- Name: email_wysl_zlec email_wysl_zlec_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_wysl_zlec
    ADD CONSTRAINT email_wysl_zlec_pkey PRIMARY KEY (id);


--
-- TOC entry 2861 (class 2606 OID 9805137)
-- Name: enm_email_typ enm_email_typ_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_email_typ
    ADD CONSTRAINT enm_email_typ_pkey PRIMARY KEY (id);


--
-- TOC entry 2863 (class 2606 OID 9805139)
-- Name: enm_jezyk enm_jezyk_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_jezyk
    ADD CONSTRAINT enm_jezyk_pkey PRIMARY KEY (id);


--
-- TOC entry 2866 (class 2606 OID 9805141)
-- Name: enm_miejsce_zlecenia enm_miejsce_zlecenia_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_miejsce_zlecenia
    ADD CONSTRAINT enm_miejsce_zlecenia_pkey PRIMARY KEY (id);


--
-- TOC entry 2869 (class 2606 OID 9805143)
-- Name: enm_nasz_bank_konto enm_nasz_bank_konto_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_nasz_bank_konto
    ADD CONSTRAINT enm_nasz_bank_konto_pkey PRIMARY KEY (id);


--
-- TOC entry 2873 (class 2606 OID 9805145)
-- Name: enm_status_apk_mobilnej enm_status_apk_mobilnej_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_status_apk_mobilnej
    ADD CONSTRAINT enm_status_apk_mobilnej_pkey PRIMARY KEY (id);


--
-- TOC entry 2875 (class 2606 OID 9805147)
-- Name: enm_typ_wal_faktury enm_typ_wal_faktury_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_typ_wal_faktury
    ADD CONSTRAINT enm_typ_wal_faktury_pkey PRIMARY KEY (nazwa);


--
-- TOC entry 2878 (class 2606 OID 9805149)
-- Name: enm_typ_zlecenia enm_typ_zlecenia_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_typ_zlecenia
    ADD CONSTRAINT enm_typ_zlecenia_pkey PRIMARY KEY (id);


--
-- TOC entry 2880 (class 2606 OID 9805151)
-- Name: enm_wal_pln enm_wal_pln_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_wal_pln
    ADD CONSTRAINT enm_wal_pln_pkey PRIMARY KEY (wal_pln);


--
-- TOC entry 2871 (class 2606 OID 9805153)
-- Name: enm_oc_typ enum_oc_typ_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY enm_oc_typ
    ADD CONSTRAINT enum_oc_typ_pkey PRIMARY KEY (oc_przew_sped);


--
-- TOC entry 2882 (class 2606 OID 9805155)
-- Name: exc_komp_zoom exc_komp_zoom_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY exc_komp_zoom
    ADD CONSTRAINT exc_komp_zoom_pkey PRIMARY KEY (id);


--
-- TOC entry 2907 (class 2606 OID 9805157)
-- Name: grupa_uprawnienia grupa_uprawnienia_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY grupa_uprawnienia
    ADD CONSTRAINT grupa_uprawnienia_pkey PRIMARY KEY (id);


--
-- TOC entry 2911 (class 2606 OID 9805159)
-- Name: grupa_uzytkownikow grupa_uzytkownikow_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY grupa_uzytkownikow
    ADD CONSTRAINT grupa_uzytkownikow_pkey PRIMARY KEY (id);


--
-- TOC entry 2884 (class 2606 OID 9805161)
-- Name: exc_komp_zoom ip_file; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY exc_komp_zoom
    ADD CONSTRAINT ip_file UNIQUE (ip_addr, file_name);


--
-- TOC entry 2913 (class 2606 OID 9805163)
-- Name: kierowca kierowca_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kierowca
    ADD CONSTRAINT kierowca_pkey PRIMARY KEY (id);


--
-- TOC entry 2915 (class 2606 OID 9805165)
-- Name: kierowca_przewoznik kierowca_przewoznik_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kierowca_przewoznik
    ADD CONSTRAINT kierowca_przewoznik_pkey PRIMARY KEY (kierowca_id, przewoznik_id);


--
-- TOC entry 2794 (class 2606 OID 9805167)
-- Name: klient klient_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient
    ADD CONSTRAINT klient_pkey PRIMARY KEY (id);


--
-- TOC entry 2796 (class 2606 OID 9805169)
-- Name: kod_poczt_1 kod_pocztowy1_ak1; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kod_poczt_1
    ADD CONSTRAINT kod_pocztowy1_ak1 UNIQUE (kraj_id, kp1_kod);


--
-- TOC entry 2799 (class 2606 OID 9805171)
-- Name: kod_poczt_1 kod_pocztowy1_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kod_poczt_1
    ADD CONSTRAINT kod_pocztowy1_pkey PRIMARY KEY (id);


--
-- TOC entry 2917 (class 2606 OID 9805173)
-- Name: konfiguracja konfiguracja_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY konfiguracja
    ADD CONSTRAINT konfiguracja_pkey PRIMARY KEY (id);


--
-- TOC entry 2919 (class 2606 OID 9805175)
-- Name: kontakt_do_kontrahenta kontakt_do_kontrah_tel_kierowca; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontakt_do_kontrahenta
    ADD CONSTRAINT kontakt_do_kontrah_tel_kierowca UNIQUE (telefon, kierowca_id);


--
-- TOC entry 2921 (class 2606 OID 9805177)
-- Name: kontakt_do_kontrahenta kontakt_do_kontrahenta_id_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontakt_do_kontrahenta
    ADD CONSTRAINT kontakt_do_kontrahenta_id_key UNIQUE (id, pozycja);


--
-- TOC entry 2923 (class 2606 OID 9805179)
-- Name: kontakt_do_kontrahenta kontakt_do_kontrahenta_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontakt_do_kontrahenta
    ADD CONSTRAINT kontakt_do_kontrahenta_pkey PRIMARY KEY (id);


--
-- TOC entry 2802 (class 2606 OID 10307586)
-- Name: kontrahent kontrahent_id_adres_krsp_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontrahent
    ADD CONSTRAINT kontrahent_id_adres_krsp_key UNIQUE (id_adres_krsp);


--
-- TOC entry 2804 (class 2606 OID 10307588)
-- Name: kontrahent kontrahent_id_adres_siedz_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontrahent
    ADD CONSTRAINT kontrahent_id_adres_siedz_key UNIQUE (id_adres_siedz);


--
-- TOC entry 2807 (class 2606 OID 9805181)
-- Name: kontrahent kontrahent_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontrahent
    ADD CONSTRAINT kontrahent_pkey PRIMARY KEY (id);


--
-- TOC entry 2809 (class 2606 OID 9805183)
-- Name: kraj kraj_ak1; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kraj
    ADD CONSTRAINT kraj_ak1 UNIQUE (kraj_id);


--
-- TOC entry 2811 (class 2606 OID 9805185)
-- Name: kraj kraj_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kraj
    ADD CONSTRAINT kraj_pkey PRIMARY KEY (id);


--
-- TOC entry 2815 (class 2606 OID 9805187)
-- Name: miasto_kod_poczt_1 miasto_kod_pocztowy1_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miasto_kod_poczt_1
    ADD CONSTRAINT miasto_kod_pocztowy1_pkey PRIMARY KEY (id);


--
-- TOC entry 2813 (class 2606 OID 9805189)
-- Name: miasto miasto_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miasto
    ADD CONSTRAINT miasto_pkey PRIMARY KEY (id);


--
-- TOC entry 2820 (class 2606 OID 9805191)
-- Name: miejsce_zal_rozl miejsce_zal_rozl_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miejsce_zal_rozl
    ADD CONSTRAINT miejsce_zal_rozl_pkey PRIMARY KEY (id_miejsce);


--
-- TOC entry 2925 (class 2606 OID 9805193)
-- Name: nacz_przew nacz_przew_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY nacz_przew
    ADD CONSTRAINT nacz_przew_pkey PRIMARY KEY (id);


--
-- TOC entry 2927 (class 2606 OID 9805195)
-- Name: nacz_przew nacz_przew_uniq_nacz_przew; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY nacz_przew
    ADD CONSTRAINT nacz_przew_uniq_nacz_przew UNIQUE (nr_rej_naczepa, id_przewoz);


--
-- TOC entry 2930 (class 2606 OID 9805197)
-- Name: naczepa naczepa_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY naczepa
    ADD CONSTRAINT naczepa_pkey PRIMARY KEY (nacz_nr_rej);


--
-- TOC entry 2932 (class 2606 OID 9805199)
-- Name: param_auta param_auta_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY param_auta
    ADD CONSTRAINT param_auta_pkey PRIMARY KEY (id);


--
-- TOC entry 2934 (class 2606 OID 9805201)
-- Name: param_auta param_auta_poz_porz_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY param_auta
    ADD CONSTRAINT param_auta_poz_porz_key UNIQUE (poz_porz, rodzaj);


--
-- TOC entry 2936 (class 2606 OID 9805203)
-- Name: param_auta param_auta_rodzaj_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY param_auta
    ADD CONSTRAINT param_auta_rodzaj_key UNIQUE (rodzaj, wartosc);


--
-- TOC entry 2938 (class 2606 OID 9805205)
-- Name: parametry_auta parametry_auta_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY parametry_auta
    ADD CONSTRAINT parametry_auta_pkey PRIMARY KEY (id);


--
-- TOC entry 2940 (class 2606 OID 9805207)
-- Name: parametry_auta parametry_auta_poz_porz_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY parametry_auta
    ADD CONSTRAINT parametry_auta_poz_porz_key UNIQUE (poz_porz, rodzaj_id);


--
-- TOC entry 2942 (class 2606 OID 9805209)
-- Name: parametry_auta parametry_auta_rodzaj_id_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY parametry_auta
    ADD CONSTRAINT parametry_auta_rodzaj_id_key UNIQUE (rodzaj_id, wartosc);


--
-- TOC entry 2944 (class 2606 OID 9805211)
-- Name: parametry_auta_rodzaj parametry_auta_rodzaj_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY parametry_auta_rodzaj
    ADD CONSTRAINT parametry_auta_rodzaj_pkey PRIMARY KEY (id);


--
-- TOC entry 2946 (class 2606 OID 9805213)
-- Name: prom_trasa prom_trasa_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY prom_trasa
    ADD CONSTRAINT prom_trasa_pkey PRIMARY KEY (id);


--
-- TOC entry 2886 (class 2606 OID 9805215)
-- Name: przewoznik_lic_kraj przewoznik_lic_kraj_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_kraj
    ADD CONSTRAINT przewoznik_lic_kraj_pkey PRIMARY KEY (id);


--
-- TOC entry 2888 (class 2606 OID 9805217)
-- Name: przewoznik_lic_maluch przewoznik_lic_maluch_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_maluch
    ADD CONSTRAINT przewoznik_lic_maluch_pkey PRIMARY KEY (id);


--
-- TOC entry 2890 (class 2606 OID 9805219)
-- Name: przewoznik_lic_mnar przewoznik_lic_mnar_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_mnar
    ADD CONSTRAINT przewoznik_lic_mnar_pkey PRIMARY KEY (id);


--
-- TOC entry 2817 (class 2606 OID 9805221)
-- Name: przewoznik przewoznik_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik
    ADD CONSTRAINT przewoznik_pkey PRIMARY KEY (id);


--
-- TOC entry 2948 (class 2606 OID 9805223)
-- Name: restrykcje restrykcje_new_new_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY restrykcje
    ADD CONSTRAINT restrykcje_new_new_pkey PRIMARY KEY (id);


--
-- TOC entry 2950 (class 2606 OID 9805225)
-- Name: restrykcje restrykcje_uniq_restrykcja; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY restrykcje
    ADD CONSTRAINT restrykcje_uniq_restrykcja UNIQUE (utworz, klient_id, miejsce_id, przewoz_id, nacz_nr_rej, xl_certyf, typ_nacz_id);


--
-- TOC entry 2952 (class 2606 OID 9805227)
-- Name: rozmowa_archiwum rozmowa_archiwum_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_archiwum
    ADD CONSTRAINT rozmowa_archiwum_pkey PRIMARY KEY (id);


--
-- TOC entry 2954 (class 2606 OID 9805229)
-- Name: rozmowa_bufor rozmowa_bufor_pk; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_bufor
    ADD CONSTRAINT rozmowa_bufor_pk PRIMARY KEY (rodzaj_id, id);


--
-- TOC entry 2959 (class 2606 OID 9805231)
-- Name: rozmowa_log rozmowa_log_pk; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_log
    ADD CONSTRAINT rozmowa_log_pk PRIMARY KEY (czas_wejscia, calling);


--
-- TOC entry 2893 (class 2606 OID 9805233)
-- Name: samochod samochod_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY samochod
    ADD CONSTRAINT samochod_pkey PRIMARY KEY (id);


--
-- TOC entry 2964 (class 2606 OID 9805235)
-- Name: sesja sesja_pk; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY sesja
    ADD CONSTRAINT sesja_pk PRIMARY KEY (id);


--
-- TOC entry 2992 (class 2606 OID 9805237)
-- Name: zlec_sggl sggl_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_sggl
    ADD CONSTRAINT sggl_pkey PRIMARY KEY (id_zlec);


--
-- TOC entry 2986 (class 2606 OID 9805239)
-- Name: typ_auta typ_auta_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY typ_auta
    ADD CONSTRAINT typ_auta_pkey PRIMARY KEY (id);


--
-- TOC entry 2855 (class 2606 OID 9805241)
-- Name: email_grupa uniq_id_grupa; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_grupa
    ADD CONSTRAINT uniq_id_grupa UNIQUE (id, id_element);


--
-- TOC entry 2847 (class 2606 OID 9805243)
-- Name: email_adres uniq_kontrah_email; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres
    ADD CONSTRAINT uniq_kontrah_email UNIQUE (email, kontrah_id);


--
-- TOC entry 2849 (class 2606 OID 9805245)
-- Name: email_adres uniq_kontrah_sort_rodo; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres
    ADD CONSTRAINT uniq_kontrah_sort_rodo UNIQUE (kontrah_id, sort_rodo);


--
-- TOC entry 2851 (class 2606 OID 9805247)
-- Name: email_adres uniq_kontrah_sort_zlec_kli; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres
    ADD CONSTRAINT uniq_kontrah_sort_zlec_kli UNIQUE (kontrah_id, sort_zlec_kli);


--
-- TOC entry 2853 (class 2606 OID 9805249)
-- Name: email_adres uniq_kontrah_sort_zlec_przew; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres
    ADD CONSTRAINT uniq_kontrah_sort_zlec_przew UNIQUE (kontrah_id, sort_zlec_przew);


--
-- TOC entry 2988 (class 2606 OID 9805251)
-- Name: urzadzenie urzadzenie_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY urzadzenie
    ADD CONSTRAINT urzadzenie_pkey PRIMARY KEY (id);


--
-- TOC entry 2895 (class 2606 OID 9805253)
-- Name: uzytkownik uzytkownik_login_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY uzytkownik
    ADD CONSTRAINT uzytkownik_login_key UNIQUE (login);


--
-- TOC entry 2897 (class 2606 OID 9805255)
-- Name: uzytkownik uzytkownik_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY uzytkownik
    ADD CONSTRAINT uzytkownik_pkey PRIMARY KEY (id);


--
-- TOC entry 2990 (class 2606 OID 9805257)
-- Name: waluta waluta_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY waluta
    ADD CONSTRAINT waluta_pkey PRIMARY KEY (waluta_skrot);


--
-- TOC entry 2967 (class 2606 OID 9805259)
-- Name: zestaw zestaw_kierowca_id_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_kierowca_id_key UNIQUE (kierowca_id);


--
-- TOC entry 2969 (class 2606 OID 9805261)
-- Name: zestaw zestaw_nacz_nr_rej_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_nacz_nr_rej_key UNIQUE (nacz_nr_rej);


--
-- TOC entry 2971 (class 2606 OID 9805263)
-- Name: zestaw zestaw_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_pkey PRIMARY KEY (id);


--
-- TOC entry 2973 (class 2606 OID 9805265)
-- Name: zestaw zestaw_sam_nr_rej_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_sam_nr_rej_key UNIQUE (sam_nr_rej);


--
-- TOC entry 2822 (class 2606 OID 9805267)
-- Name: zlec_adresy zlec_adresy_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_adresy
    ADD CONSTRAINT zlec_adresy_pkey PRIMARY KEY (id);


--
-- TOC entry 2901 (class 2606 OID 9805269)
-- Name: zlec_kierowca zlec_kierowca_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_kierowca
    ADD CONSTRAINT zlec_kierowca_pkey PRIMARY KEY (id_zlec);


--
-- TOC entry 2975 (class 2606 OID 9805271)
-- Name: zlec_promy zlec_promy_idx; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_promy
    ADD CONSTRAINT zlec_promy_idx PRIMARY KEY (id_zlec_prm, id_zlec_trp);


--
-- TOC entry 2903 (class 2606 OID 9805273)
-- Name: zlecenie zlecenie_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_pkey PRIMARY KEY (id);


--
-- TOC entry 2977 (class 2606 OID 9805275)
-- Name: zlecenie_prm zlecenie_prm_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_prm
    ADD CONSTRAINT zlecenie_prm_pkey PRIMARY KEY (id_zlec);


--
-- TOC entry 2824 (class 2606 OID 9805277)
-- Name: zlecenie_trp zlecenie_trp_id_key; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_trp
    ADD CONSTRAINT zlecenie_trp_id_key UNIQUE (id_zlec);


--
-- TOC entry 2826 (class 2606 OID 9805279)
-- Name: zlecenie_trp zlecenie_trp_pkey; Type: CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_trp
    ADD CONSTRAINT zlecenie_trp_pkey PRIMARY KEY (nr_zlec_naszego);


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 2994 (class 2606 OID 9805281)
-- Name: geofencing geofencing_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY geofencing
    ADD CONSTRAINT geofencing_pkey PRIMARY KEY (id);


--
-- TOC entry 2996 (class 2606 OID 9805283)
-- Name: grupa grupa_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY grupa
    ADD CONSTRAINT grupa_pkey PRIMARY KEY (id);


--
-- TOC entry 2998 (class 2606 OID 9805285)
-- Name: grupa_uprawnienie grupa_uprawnienia_pk; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY grupa_uprawnienie
    ADD CONSTRAINT grupa_uprawnienia_pk PRIMARY KEY (grupa_id, uprawnienie_id);


--
-- TOC entry 2982 (class 2606 OID 9805287)
-- Name: telefon_monitorowany kierowca_monitorowany_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY telefon_monitorowany
    ADD CONSTRAINT kierowca_monitorowany_pkey PRIMARY KEY (telefon);


--
-- TOC entry 3000 (class 2606 OID 9805289)
-- Name: kolor_motyw kolor_motyw_nazwa_key; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY kolor_motyw
    ADD CONSTRAINT kolor_motyw_nazwa_key UNIQUE (nazwa);


--
-- TOC entry 3002 (class 2606 OID 9805291)
-- Name: kolor_motyw kolor_motyw_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY kolor_motyw
    ADD CONSTRAINT kolor_motyw_pkey PRIMARY KEY (id);


--
-- TOC entry 2979 (class 2606 OID 9805293)
-- Name: pozycja pozycja_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY pozycja
    ADD CONSTRAINT pozycja_pkey PRIMARY KEY (id);


--
-- TOC entry 3004 (class 2606 OID 9805295)
-- Name: sms_braki sms_braki_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY sms_braki
    ADD CONSTRAINT sms_braki_pkey PRIMARY KEY (id);


--
-- TOC entry 3006 (class 2606 OID 9805297)
-- Name: uprawnienie uprawnienie_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY uprawnienie
    ADD CONSTRAINT uprawnienie_pkey PRIMARY KEY (id);


--
-- TOC entry 3008 (class 2606 OID 9805299)
-- Name: uzytkownik uzytkownik_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY uzytkownik
    ADD CONSTRAINT uzytkownik_pkey PRIMARY KEY (id);


--
-- TOC entry 2984 (class 2606 OID 9805301)
-- Name: wiadomosc wiadomosc_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY wiadomosc
    ADD CONSTRAINT wiadomosc_pkey PRIMARY KEY (id);


--
-- TOC entry 3010 (class 2606 OID 9805303)
-- Name: zdjecie zdjecie_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY zdjecie
    ADD CONSTRAINT zdjecie_pkey PRIMARY KEY (id);


--
-- TOC entry 2905 (class 2606 OID 9805305)
-- Name: zlecenie_monitorowane zlecenie_monitorowane_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY zlecenie_monitorowane
    ADD CONSTRAINT zlecenie_monitorowane_pkey PRIMARY KEY (nr_zlec_naszego);


--
-- TOC entry 3012 (class 2606 OID 9805307)
-- Name: zlecenie_wyslane zlecenie_wyslane_pkey; Type: CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY zlecenie_wyslane
    ADD CONSTRAINT zlecenie_wyslane_pkey PRIMARY KEY (id);


SET search_path = public, pg_catalog;

--
-- TOC entry 2864 (class 1259 OID 9805308)
-- Name: enm_miejsce_zlecenia_nazwa_key; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX enm_miejsce_zlecenia_nazwa_key ON public.enm_miejsce_zlecenia USING btree (nazwa);


--
-- TOC entry 2867 (class 1259 OID 9805309)
-- Name: enm_nasz_bank_konto_nazwa_key; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX enm_nasz_bank_konto_nazwa_key ON public.enm_nasz_bank_konto USING btree (nazwa);


--
-- TOC entry 2876 (class 1259 OID 9805310)
-- Name: enm_typ_zlecenia_nazwa_key; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX enm_typ_zlecenia_nazwa_key ON public.enm_typ_zlecenia USING btree (nazwa);


--
-- TOC entry 2955 (class 1259 OID 9805311)
-- Name: fk1_rozmowa_log_uzytkownik; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX fk1_rozmowa_log_uzytkownik ON public.rozmowa_log USING btree (uzytkownik_id);


--
-- TOC entry 2831 (class 1259 OID 9805312)
-- Name: fk_blokada_proc; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX fk_blokada_proc ON public.blokada USING btree (procpid, backend_start);


--
-- TOC entry 2908 (class 1259 OID 9805313)
-- Name: fki_fk1_urzadzemoe; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX fki_fk1_urzadzemoe ON public.grupa_uzytkownikow USING btree (urzadzenie_id);


--
-- TOC entry 2956 (class 1259 OID 9805314)
-- Name: fki_rozmowa_log_kdh; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX fki_rozmowa_log_kdh ON public.rozmowa_log USING btree (kontakt_do_kontrahenta_id);


--
-- TOC entry 2962 (class 1259 OID 9805315)
-- Name: fki_sesja_uzytkownik; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX fki_sesja_uzytkownik ON public.sesja USING btree (uzytkownik_login);


--
-- TOC entry 2909 (class 1259 OID 9805316)
-- Name: fki_urzadzenie; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX fki_urzadzenie ON public.grupa_uzytkownikow USING btree (urzadzenie_id);


--
-- TOC entry 2965 (class 1259 OID 9805317)
-- Name: kier_sam_nacz_key; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX kier_sam_nacz_key ON public.zestaw USING btree (kierowca_id, sam_nr_rej, nacz_nr_rej);


--
-- TOC entry 2797 (class 1259 OID 9805318)
-- Name: kod_pocztowy1_fk1; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX kod_pocztowy1_fk1 ON public.kod_poczt_1 USING btree (kraj_id);


--
-- TOC entry 2800 (class 1259 OID 9805319)
-- Name: kontrahent_czas_mod; Type: INDEX; Schema: public; Owner: rm
--

CREATE INDEX kontrahent_czas_mod ON public.kontrahent USING btree (czas_ost_wykorz);


--
-- TOC entry 2805 (class 1259 OID 9805320)
-- Name: kontrahent_nazwa_ak1; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX kontrahent_nazwa_ak1 ON public.kontrahent USING btree (nazwa_skrocona);


--
-- TOC entry 2818 (class 1259 OID 9805321)
-- Name: miejsce_zal_rozl_idx; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX miejsce_zal_rozl_idx ON public.miejsce_zal_rozl USING btree (miejsce_zlecenia, id_klient, id_kontrah);


--
-- TOC entry 2928 (class 1259 OID 9805322)
-- Name: naczepa_nr_rej_key; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX naczepa_nr_rej_key ON public.naczepa USING btree (nacz_nr_rej);


--
-- TOC entry 2957 (class 1259 OID 9805323)
-- Name: rozmowa_log_ak1; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX rozmowa_log_ak1 ON public.rozmowa_log USING btree (callid);


--
-- TOC entry 2891 (class 1259 OID 9805324)
-- Name: samochod_id_key; Type: INDEX; Schema: public; Owner: rm
--

CREATE UNIQUE INDEX samochod_id_key ON public.samochod USING btree (sam_nr_rej);


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 2980 (class 1259 OID 9805325)
-- Name: pozycja_samoch_czas_idx; Type: INDEX; Schema: smartloc; Owner: rm
--

CREATE UNIQUE INDEX pozycja_samoch_czas_idx ON smartloc.pozycja USING btree (c, samochod_id);


SET search_path = public, pg_catalog;

--
-- TOC entry 3114 (class 2620 OID 9805326)
-- Name: kierowca kierowca_czas_mod_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER kierowca_czas_mod_tr BEFORE INSERT OR UPDATE ON public.kierowca FOR EACH ROW EXECUTE PROCEDURE czas_ost_wykorz();


--
-- TOC entry 3115 (class 2620 OID 9805327)
-- Name: kontakt_do_kontrahenta kontakt_czas_ost_wykorz_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER kontakt_czas_ost_wykorz_tr AFTER INSERT OR UPDATE ON public.kontakt_do_kontrahenta FOR EACH ROW EXECUTE PROCEDURE czas_ost_wykorz();


--
-- TOC entry 3116 (class 2620 OID 9805328)
-- Name: kontakt_do_kontrahenta kontakt_do_kontrahenta_dodaj_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER kontakt_do_kontrahenta_dodaj_tr AFTER INSERT ON public.kontakt_do_kontrahenta FOR EACH ROW EXECUTE PROCEDURE sl_kontakt_dodaj();


--
-- TOC entry 3117 (class 2620 OID 9805329)
-- Name: kontakt_do_kontrahenta kontakt_do_kontrahenta_usun_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER kontakt_do_kontrahenta_usun_tr AFTER DELETE ON public.kontakt_do_kontrahenta FOR EACH ROW EXECUTE PROCEDURE sl_kontakt_usun();


--
-- TOC entry 3118 (class 2620 OID 9805330)
-- Name: kontakt_do_kontrahenta kontakt_do_kontrahenta_zmiana_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER kontakt_do_kontrahenta_zmiana_tr AFTER UPDATE ON public.kontakt_do_kontrahenta FOR EACH ROW EXECUTE PROCEDURE sl_kontakt_zmiana();

ALTER TABLE kontakt_do_kontrahenta DISABLE TRIGGER kontakt_do_kontrahenta_zmiana_tr;


--
-- TOC entry 3111 (class 2620 OID 9805331)
-- Name: kontrahent kontrahent_czas_mod_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER kontrahent_czas_mod_tr BEFORE UPDATE ON public.kontrahent FOR EACH ROW EXECUTE PROCEDURE czas_ost_wykorz_kontrah();


--
-- TOC entry 3112 (class 2620 OID 9805332)
-- Name: kontrahent kontrahent_czas_utworz_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER kontrahent_czas_utworz_tr BEFORE INSERT ON public.kontrahent FOR EACH ROW EXECUTE PROCEDURE czas_utworz();


--
-- TOC entry 3119 (class 2620 OID 9805333)
-- Name: naczepa naczepa_czas_mod_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER naczepa_czas_mod_tr BEFORE INSERT OR UPDATE ON public.naczepa FOR EACH ROW EXECUTE PROCEDURE czas_ost_wykorz();


--
-- TOC entry 3113 (class 2620 OID 9805334)
-- Name: samochod samochod_czas_mod_tr; Type: TRIGGER; Schema: public; Owner: rm
--

CREATE TRIGGER samochod_czas_mod_tr BEFORE INSERT OR UPDATE ON public.samochod FOR EACH ROW EXECUTE PROCEDURE czas_ost_wykorz();


--
-- TOC entry 3033 (class 2606 OID 9805335)
-- Name: adr_naczepa FK_adr; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adr_naczepa
    ADD CONSTRAINT "FK_adr" FOREIGN KEY (adr_id) REFERENCES adr(id);


--
-- TOC entry 3014 (class 2606 OID 9805340)
-- Name: klient FK_klient_kontrah; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient
    ADD CONSTRAINT "FK_klient_kontrah" FOREIGN KEY (id) REFERENCES kontrahent(id);


--
-- TOC entry 3023 (class 2606 OID 9805345)
-- Name: miasto_kod_poczt_1 FK_kod_pocztowy1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miasto_kod_poczt_1
    ADD CONSTRAINT "FK_kod_pocztowy1" FOREIGN KEY (kod_poczt_1_id) REFERENCES kod_poczt_1(id) ON UPDATE CASCADE;


--
-- TOC entry 3024 (class 2606 OID 9805350)
-- Name: miasto_kod_poczt_1 FK_miasto; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miasto_kod_poczt_1
    ADD CONSTRAINT "FK_miasto" FOREIGN KEY (miasto_id) REFERENCES miasto(id) MATCH FULL ON DELETE CASCADE;


--
-- TOC entry 3026 (class 2606 OID 9805355)
-- Name: miejsce_zal_rozl FK_miejsce_klient; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miejsce_zal_rozl
    ADD CONSTRAINT "FK_miejsce_klient" FOREIGN KEY (id_klient) REFERENCES klient(id);


--
-- TOC entry 3027 (class 2606 OID 9805360)
-- Name: miejsce_zal_rozl FK_miejsce_kontrah; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miejsce_zal_rozl
    ADD CONSTRAINT "FK_miejsce_kontrah" FOREIGN KEY (id_kontrah) REFERENCES kontrahent(id);


--
-- TOC entry 3025 (class 2606 OID 9805365)
-- Name: przewoznik FK_przewoz_kontrah; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik
    ADD CONSTRAINT "FK_przewoz_kontrah" FOREIGN KEY (id) REFERENCES kontrahent(id);


--
-- TOC entry 3013 (class 2606 OID 9805370)
-- Name: adres adres_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY adres
    ADD CONSTRAINT adres_fk FOREIGN KEY (id_miasto_kod1) REFERENCES miasto_kod_poczt_1(id);


--
-- TOC entry 3050 (class 2606 OID 9805375)
-- Name: przewoznik_polisa_oc akcept_polisa_oc_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_polisa_oc
    ADD CONSTRAINT akcept_polisa_oc_fk FOREIGN KEY (przew_sped) REFERENCES enm_oc_typ(oc_przew_sped);


--
-- TOC entry 3051 (class 2606 OID 9805380)
-- Name: przewoznik_polisa_oc akcept_polisa_oc_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_polisa_oc
    ADD CONSTRAINT akcept_polisa_oc_fk1 FOREIGN KEY (waluta) REFERENCES waluta(waluta_skrot);


--
-- TOC entry 3057 (class 2606 OID 9805385)
-- Name: zlec_autoryzacja autoryzacja_nr_zlecenia_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_autoryzacja
    ADD CONSTRAINT autoryzacja_nr_zlecenia_fkey FOREIGN KEY (id_zlec) REFERENCES zlecenie(id);


--
-- TOC entry 3039 (class 2606 OID 9805390)
-- Name: dostawca_biala_lista dostawca_biala_lista_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY dostawca_biala_lista
    ADD CONSTRAINT dostawca_biala_lista_fk FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id);


--
-- TOC entry 3036 (class 2606 OID 9805395)
-- Name: dostawca dostawca_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY dostawca
    ADD CONSTRAINT dostawca_fk FOREIGN KEY (koszt_typ_walut) REFERENCES enm_typ_wal_faktury(nazwa) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3037 (class 2606 OID 9805400)
-- Name: dostawca dostawca_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY dostawca
    ADD CONSTRAINT dostawca_fk1 FOREIGN KEY (koszt_wal_pln) REFERENCES enm_wal_pln(wal_pln);


--
-- TOC entry 3038 (class 2606 OID 9805405)
-- Name: dostawca dostawca_kontrahent_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY dostawca
    ADD CONSTRAINT dostawca_kontrahent_fk FOREIGN KEY (id) REFERENCES kontrahent(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3041 (class 2606 OID 10307598)
-- Name: email_adres email_adres_kontrah_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres
    ADD CONSTRAINT email_adres_kontrah_id_fkey FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id);


--
-- TOC entry 3042 (class 2606 OID 9805410)
-- Name: email_grupa email_grupa_id_element_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_grupa
    ADD CONSTRAINT email_grupa_id_element_fkey FOREIGN KEY (id_element) REFERENCES email_adres(id);


--
-- TOC entry 3043 (class 2606 OID 9805415)
-- Name: email_grupa email_grupa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_grupa
    ADD CONSTRAINT email_grupa_id_fkey FOREIGN KEY (id) REFERENCES email_adres(id);


--
-- TOC entry 3040 (class 2606 OID 9805420)
-- Name: email_adres email_kontrah_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_adres
    ADD CONSTRAINT email_kontrah_id_fkey FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id);


--
-- TOC entry 3044 (class 2606 OID 9805425)
-- Name: email_wysl_zlec email_wysl_zlec_email_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_wysl_zlec
    ADD CONSTRAINT email_wysl_zlec_email_id_fkey FOREIGN KEY (email_id) REFERENCES email_wysl(id);


--
-- TOC entry 3045 (class 2606 OID 9805430)
-- Name: email_wysl_zlec email_wysl_zlec_typ_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_wysl_zlec
    ADD CONSTRAINT email_wysl_zlec_typ_fkey FOREIGN KEY (typ) REFERENCES enm_email_typ(id);


--
-- TOC entry 3046 (class 2606 OID 9805435)
-- Name: email_wysl_zlec email_wysl_zlec_zlec_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY email_wysl_zlec
    ADD CONSTRAINT email_wysl_zlec_zlec_id_fkey FOREIGN KEY (zlec_id) REFERENCES zlecenie(id);


--
-- TOC entry 3071 (class 2606 OID 9805440)
-- Name: grupa_uzytkownikow fk1_urzadzemoe; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY grupa_uzytkownikow
    ADD CONSTRAINT fk1_urzadzemoe FOREIGN KEY (urzadzenie_id) REFERENCES urzadzenie(id);


--
-- TOC entry 3054 (class 2606 OID 9805445)
-- Name: uzytkownik fk1cd9261d52771af4; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY uzytkownik
    ADD CONSTRAINT fk1cd9261d52771af4 FOREIGN KEY (grupauzytkownikow_id) REFERENCES grupa_uzytkownikow(id);


--
-- TOC entry 3055 (class 2606 OID 9805450)
-- Name: uzytkownik fk1cd9261d8903c980; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY uzytkownik
    ADD CONSTRAINT fk1cd9261d8903c980 FOREIGN KEY (urzadzenie_id) REFERENCES urzadzenie(id);


--
-- TOC entry 3085 (class 2606 OID 9805455)
-- Name: rozmowa_archiwum fk55d5d1d2ab520460; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_archiwum
    ADD CONSTRAINT fk55d5d1d2ab520460 FOREIGN KEY (kontrahent_id) REFERENCES kontrahent(id);


--
-- TOC entry 3087 (class 2606 OID 9805460)
-- Name: rozmowa_bufor fkcaee8320ab520460; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_bufor
    ADD CONSTRAINT fkcaee8320ab520460 FOREIGN KEY (kontrahent_id) REFERENCES kontrahent(id);


--
-- TOC entry 3091 (class 2606 OID 9805465)
-- Name: sesja fki_sesja_uzytkownik; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY sesja
    ADD CONSTRAINT fki_sesja_uzytkownik FOREIGN KEY (uzytkownik_login) REFERENCES uzytkownik(login);


--
-- TOC entry 3075 (class 2606 OID 9805470)
-- Name: kontakt_do_kontrahenta kdk_kontrahent_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontakt_do_kontrahenta
    ADD CONSTRAINT kdk_kontrahent_fk FOREIGN KEY (kontrahent_id) REFERENCES kontrahent(id);


--
-- TOC entry 3076 (class 2606 OID 9805475)
-- Name: kontakt_do_kontrahenta kdk_uzytkownik_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontakt_do_kontrahenta
    ADD CONSTRAINT kdk_uzytkownik_fk FOREIGN KEY (uzytkownik_id) REFERENCES uzytkownik(id) ON DELETE CASCADE;


--
-- TOC entry 3073 (class 2606 OID 9805480)
-- Name: kierowca_przewoznik kierowca_przewoznik_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kierowca_przewoznik
    ADD CONSTRAINT kierowca_przewoznik_fk FOREIGN KEY (kierowca_id) REFERENCES kierowca(id) ON DELETE CASCADE;


--
-- TOC entry 3074 (class 2606 OID 9805485)
-- Name: kierowca_przewoznik kierowca_przewoznik_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kierowca_przewoznik
    ADD CONSTRAINT kierowca_przewoznik_fk1 FOREIGN KEY (przewoznik_id) REFERENCES przewoznik(id) ON UPDATE RESTRICT ON DELETE CASCADE;


--
-- TOC entry 3072 (class 2606 OID 9805490)
-- Name: kierowca kierowca_rodo_email_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kierowca
    ADD CONSTRAINT kierowca_rodo_email_id_fkey FOREIGN KEY (rodo_email_id) REFERENCES email_wysl(id);


--
-- TOC entry 3015 (class 2606 OID 9805495)
-- Name: klient klient_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient
    ADD CONSTRAINT klient_fk FOREIGN KEY (sprzed_typ_walut) REFERENCES enm_typ_wal_faktury(nazwa) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3034 (class 2606 OID 9805500)
-- Name: klient_limit_staly klient_limit_staly_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient_limit_staly
    ADD CONSTRAINT klient_limit_staly_fk FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id);


--
-- TOC entry 3035 (class 2606 OID 9805505)
-- Name: klient_limit_tymcz klient_limit_tymcz_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient_limit_tymcz
    ADD CONSTRAINT klient_limit_tymcz_fk FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id);


--
-- TOC entry 3016 (class 2606 OID 9805510)
-- Name: klient klient_nasz_bank_eur_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient
    ADD CONSTRAINT klient_nasz_bank_eur_fk1 FOREIGN KEY (nasz_bank_eur) REFERENCES enm_nasz_bank_konto(nazwa);


--
-- TOC entry 3017 (class 2606 OID 9805515)
-- Name: klient klient_nasz_bank_gbp_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient
    ADD CONSTRAINT klient_nasz_bank_gbp_fk1 FOREIGN KEY (nasz_bank_gbp) REFERENCES enm_nasz_bank_konto(nazwa);


--
-- TOC entry 3018 (class 2606 OID 9805520)
-- Name: klient klient_nasz_bank_pln_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient
    ADD CONSTRAINT klient_nasz_bank_pln_fk1 FOREIGN KEY (nasz_bank_pln) REFERENCES enm_nasz_bank_konto(nazwa);


--
-- TOC entry 3019 (class 2606 OID 9805525)
-- Name: klient klient_nasz_bank_sek_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY klient
    ADD CONSTRAINT klient_nasz_bank_sek_fk1 FOREIGN KEY (nasz_bank_sek) REFERENCES enm_nasz_bank_konto(nazwa);


--
-- TOC entry 3020 (class 2606 OID 9805530)
-- Name: kod_poczt_1 kod_poczt_1_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kod_poczt_1
    ADD CONSTRAINT kod_poczt_1_fk1 FOREIGN KEY (kraj_id) REFERENCES kraj(kraj_id);


--
-- TOC entry 3021 (class 2606 OID 9805535)
-- Name: kontrahent kontrahent_adr_krsp_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontrahent
    ADD CONSTRAINT kontrahent_adr_krsp_fk FOREIGN KEY (id_adres_krsp) REFERENCES adres(id) ON DELETE SET NULL;


--
-- TOC entry 3022 (class 2606 OID 9805540)
-- Name: kontrahent kontrahent_adr_siedz_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY kontrahent
    ADD CONSTRAINT kontrahent_adr_siedz_fk FOREIGN KEY (id_adres_siedz) REFERENCES adres(id) ON DELETE SET NULL;


--
-- TOC entry 3028 (class 2606 OID 9805545)
-- Name: miejsce_zal_rozl miejsce_zal_rozl_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY miejsce_zal_rozl
    ADD CONSTRAINT miejsce_zal_rozl_fk FOREIGN KEY (miejsce_zlecenia) REFERENCES enm_miejsce_zlecenia(id) ON DELETE CASCADE;


--
-- TOC entry 3077 (class 2606 OID 9805550)
-- Name: naczepa naczepa_przewoz_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY naczepa
    ADD CONSTRAINT naczepa_przewoz_id_fk FOREIGN KEY (przewoz_id) REFERENCES przewoznik(id) ON DELETE RESTRICT;


--
-- TOC entry 3098 (class 2606 OID 9805555)
-- Name: zlecenie_prm prom_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_prm
    ADD CONSTRAINT prom_id_fkey FOREIGN KEY (id_zlec) REFERENCES zlecenie(id);


--
-- TOC entry 3099 (class 2606 OID 9805560)
-- Name: zlecenie_prm prom_prom_trasa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_prm
    ADD CONSTRAINT prom_prom_trasa_fkey FOREIGN KEY (prom_trasa) REFERENCES prom_trasa(id);


--
-- TOC entry 3078 (class 2606 OID 9805565)
-- Name: prom_trasa prom_trasa_kod_docelowy_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY prom_trasa
    ADD CONSTRAINT prom_trasa_kod_docelowy_fkey FOREIGN KEY (kod_docelowy) REFERENCES kod_poczt_1(id);


--
-- TOC entry 3079 (class 2606 OID 9805570)
-- Name: prom_trasa prom_trasa_kod_wyplyniecia_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY prom_trasa
    ADD CONSTRAINT prom_trasa_kod_wyplyniecia_fkey FOREIGN KEY (kod_wyplyniecia) REFERENCES kod_poczt_1(id);


--
-- TOC entry 3080 (class 2606 OID 9805575)
-- Name: prom_trasa prom_trasa_posrednik_armat_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY prom_trasa
    ADD CONSTRAINT prom_trasa_posrednik_armat_fkey FOREIGN KEY (posrednik_armat) REFERENCES kontrahent(id);


--
-- TOC entry 3100 (class 2606 OID 9805580)
-- Name: zlecenie_prm prom_wlasc_samochodu_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_prm
    ADD CONSTRAINT prom_wlasc_samochodu_fkey FOREIGN KEY (wlasc_samochodu) REFERENCES przewoznik(id);


--
-- TOC entry 3047 (class 2606 OID 9805585)
-- Name: przewoznik_lic_kraj przewoznik_lic_kraj_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_kraj
    ADD CONSTRAINT przewoznik_lic_kraj_fk FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id) ON DELETE CASCADE;


--
-- TOC entry 3048 (class 2606 OID 9805590)
-- Name: przewoznik_lic_maluch przewoznik_lic_maluch_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_maluch
    ADD CONSTRAINT przewoznik_lic_maluch_fk FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id) ON DELETE CASCADE;


--
-- TOC entry 3049 (class 2606 OID 9805595)
-- Name: przewoznik_lic_mnar przewoznik_lic_mnar_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_lic_mnar
    ADD CONSTRAINT przewoznik_lic_mnar_fk FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id) ON DELETE CASCADE;


--
-- TOC entry 3052 (class 2606 OID 9805600)
-- Name: przewoznik_polisa_oc przewoznik_polisa_oc_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY przewoznik_polisa_oc
    ADD CONSTRAINT przewoznik_polisa_oc_fk FOREIGN KEY (kontrah_id) REFERENCES kontrahent(id);


--
-- TOC entry 3081 (class 2606 OID 9805605)
-- Name: restrykcje restrykcje_uniq_klient; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY restrykcje
    ADD CONSTRAINT restrykcje_uniq_klient FOREIGN KEY (klient_id) REFERENCES klient(id) ON DELETE CASCADE;


--
-- TOC entry 3082 (class 2606 OID 9805610)
-- Name: restrykcje restrykcje_uniq_miejsce; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY restrykcje
    ADD CONSTRAINT restrykcje_uniq_miejsce FOREIGN KEY (miejsce_id) REFERENCES miejsce_zal_rozl(id_miejsce) ON DELETE CASCADE;


--
-- TOC entry 3083 (class 2606 OID 9805615)
-- Name: restrykcje restrykcje_uniq_nacz; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY restrykcje
    ADD CONSTRAINT restrykcje_uniq_nacz FOREIGN KEY (nacz_nr_rej) REFERENCES naczepa(nacz_nr_rej) ON DELETE CASCADE;


--
-- TOC entry 3084 (class 2606 OID 9805620)
-- Name: restrykcje restrykcje_uniq_przew; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY restrykcje
    ADD CONSTRAINT restrykcje_uniq_przew FOREIGN KEY (przewoz_id) REFERENCES przewoznik(id) ON DELETE CASCADE;


--
-- TOC entry 3086 (class 2606 OID 9805625)
-- Name: rozmowa_archiwum rozmowa_archiwum_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_archiwum
    ADD CONSTRAINT rozmowa_archiwum_fk FOREIGN KEY (uzytkownik_id) REFERENCES uzytkownik(id);


--
-- TOC entry 3088 (class 2606 OID 9805630)
-- Name: rozmowa_bufor rozmowa_bufor_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_bufor
    ADD CONSTRAINT rozmowa_bufor_fk FOREIGN KEY (uzytkownik_id) REFERENCES uzytkownik(id);


--
-- TOC entry 3089 (class 2606 OID 9805635)
-- Name: rozmowa_bufor rozmowa_bufor_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_bufor
    ADD CONSTRAINT rozmowa_bufor_fk1 FOREIGN KEY (kontakt_do_kontrahenta_id) REFERENCES kontakt_do_kontrahenta(id) ON DELETE CASCADE;


--
-- TOC entry 3090 (class 2606 OID 9805640)
-- Name: rozmowa_log rozmowa_log_uzytkownik_fk1; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY rozmowa_log
    ADD CONSTRAINT rozmowa_log_uzytkownik_fk1 FOREIGN KEY (uzytkownik_id) REFERENCES uzytkownik(id);


--
-- TOC entry 3053 (class 2606 OID 9805645)
-- Name: samochod samochod_przewoz_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY samochod
    ADD CONSTRAINT samochod_przewoz_id_fk FOREIGN KEY (przewoz_id) REFERENCES przewoznik(id) ON DELETE RESTRICT;


--
-- TOC entry 3105 (class 2606 OID 9805650)
-- Name: zlec_sggl sggl_id_zlec_trp_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_sggl
    ADD CONSTRAINT sggl_id_zlec_trp_fkey FOREIGN KEY (id_zlec) REFERENCES zlecenie_trp(id_zlec);


--
-- TOC entry 3056 (class 2606 OID 9805655)
-- Name: uzytkownik uzytkownik_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY uzytkownik
    ADD CONSTRAINT uzytkownik_fk FOREIGN KEY (grupa_id) REFERENCES grupa_uprawnienia(id) ON DELETE RESTRICT;


--
-- TOC entry 3092 (class 2606 OID 9805660)
-- Name: zestaw zestaw_kierowca_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_kierowca_id_fkey FOREIGN KEY (kierowca_id) REFERENCES kierowca(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3093 (class 2606 OID 9805665)
-- Name: zestaw zestaw_nacz_nr_rej_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_nacz_nr_rej_fkey FOREIGN KEY (nacz_nr_rej) REFERENCES naczepa(nacz_nr_rej) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3094 (class 2606 OID 9805670)
-- Name: zestaw zestaw_przewoz_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_przewoz_id_fkey FOREIGN KEY (przewoz_id) REFERENCES przewoznik(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3095 (class 2606 OID 9805675)
-- Name: zestaw zestaw_sam_nr_rej_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zestaw
    ADD CONSTRAINT zestaw_sam_nr_rej_fkey FOREIGN KEY (sam_nr_rej) REFERENCES samochod(sam_nr_rej) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3029 (class 2606 OID 9805680)
-- Name: zlec_adresy zlec_adresy_id_zlec_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_adresy
    ADD CONSTRAINT zlec_adresy_id_zlec_fkey FOREIGN KEY (id_zlec) REFERENCES zlecenie(id);


--
-- TOC entry 3030 (class 2606 OID 9805685)
-- Name: zlec_adresy zlec_adresy_miejsce_zal_rozl_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_adresy
    ADD CONSTRAINT zlec_adresy_miejsce_zal_rozl_id_fkey FOREIGN KEY (miejsce_zal_rozl_id) REFERENCES miejsce_zal_rozl(id_miejsce);


--
-- TOC entry 3058 (class 2606 OID 9805690)
-- Name: zlec_kierowca zlec_kierowca_id_zlec_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_kierowca
    ADD CONSTRAINT zlec_kierowca_id_zlec_fkey FOREIGN KEY (id_zlec) REFERENCES zlecenie(id);


--
-- TOC entry 3059 (class 2606 OID 9805695)
-- Name: zlec_kierowca zlec_kierowca_kier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_kierowca
    ADD CONSTRAINT zlec_kierowca_kier_id_fkey FOREIGN KEY (kier_id) REFERENCES kierowca(id);


--
-- TOC entry 3060 (class 2606 OID 9805700)
-- Name: zlec_kierowca zlec_kierowca_samoch_wlasc_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_kierowca
    ADD CONSTRAINT zlec_kierowca_samoch_wlasc_fkey FOREIGN KEY (samoch_wlasc) REFERENCES przewoznik(id);


--
-- TOC entry 3096 (class 2606 OID 9805705)
-- Name: zlec_promy zlec_promy_id_zlec_prm_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_promy
    ADD CONSTRAINT zlec_promy_id_zlec_prm_fk FOREIGN KEY (id_zlec_prm) REFERENCES zlecenie_prm(id_zlec);


--
-- TOC entry 3097 (class 2606 OID 9805710)
-- Name: zlec_promy zlec_promy_id_zlec_trp_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlec_promy
    ADD CONSTRAINT zlec_promy_id_zlec_trp_fk FOREIGN KEY (id_zlec_trp) REFERENCES zlecenie_trp(id_zlec);


--
-- TOC entry 3061 (class 2606 OID 9805715)
-- Name: zlecenie zlecenie_kli_wal_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_kli_wal_fkey FOREIGN KEY (kli_wal) REFERENCES waluta(waluta_skrot);


--
-- TOC entry 3062 (class 2606 OID 9805720)
-- Name: zlecenie zlecenie_kli_wal_typ_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_kli_wal_typ_fk FOREIGN KEY (kli_wal_typ) REFERENCES enm_typ_wal_faktury(nazwa);


--
-- TOC entry 3063 (class 2606 OID 9805725)
-- Name: zlecenie zlecenie_klient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_klient_id_fkey FOREIGN KEY (klient_id) REFERENCES klient(id);


--
-- TOC entry 3064 (class 2606 OID 9805730)
-- Name: zlecenie zlecenie_nacz_nr_rej_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_nacz_nr_rej_fkey FOREIGN KEY (nacz_nr_rej) REFERENCES naczepa(nacz_nr_rej);


--
-- TOC entry 3065 (class 2606 OID 9805735)
-- Name: zlecenie zlecenie_podwykon_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_podwykon_id_fkey FOREIGN KEY (podwykon_id) REFERENCES przewoznik(id);


--
-- TOC entry 3066 (class 2606 OID 9805740)
-- Name: zlecenie zlecenie_przewoznik_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_przewoznik_id_fkey FOREIGN KEY (przewoznik_id) REFERENCES przewoznik(id);


--
-- TOC entry 3067 (class 2606 OID 9805745)
-- Name: zlecenie zlecenie_sam_nr_rej_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_sam_nr_rej_fkey FOREIGN KEY (sam_nr_rej) REFERENCES samochod(sam_nr_rej);


--
-- TOC entry 3068 (class 2606 OID 9805750)
-- Name: zlecenie zlecenie_sped_auto_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_sped_auto_fkey FOREIGN KEY (sped_auto) REFERENCES uzytkownik(id);


--
-- TOC entry 3069 (class 2606 OID 9805755)
-- Name: zlecenie zlecenie_sped_kli_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_sped_kli_fkey FOREIGN KEY (sped_kli) REFERENCES uzytkownik(id);


--
-- TOC entry 3031 (class 2606 OID 9805760)
-- Name: zlecenie_trp zlecenie_trp_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_trp
    ADD CONSTRAINT zlecenie_trp_id_fkey FOREIGN KEY (id_zlec) REFERENCES zlecenie(id);


--
-- TOC entry 3032 (class 2606 OID 9805765)
-- Name: zlecenie_trp zlecenie_trp_kier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie_trp
    ADD CONSTRAINT zlecenie_trp_kier_id_fkey FOREIGN KEY (kier_id) REFERENCES kierowca(id);


--
-- TOC entry 3070 (class 2606 OID 9805770)
-- Name: zlecenie zlecenie_typ_fk; Type: FK CONSTRAINT; Schema: public; Owner: rm
--

ALTER TABLE ONLY zlecenie
    ADD CONSTRAINT zlecenie_typ_fk FOREIGN KEY (zlec_typ) REFERENCES enm_typ_zlecenia(nazwa);


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 3106 (class 2606 OID 9805775)
-- Name: grupa_uprawnienie grupa_uprawnienie_grupa_id_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY grupa_uprawnienie
    ADD CONSTRAINT grupa_uprawnienie_grupa_id_fkey FOREIGN KEY (grupa_id) REFERENCES grupa(id);


--
-- TOC entry 3107 (class 2606 OID 9805780)
-- Name: grupa_uprawnienie grupa_uprawnienie_uprawnienie_id_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY grupa_uprawnienie
    ADD CONSTRAINT grupa_uprawnienie_uprawnienie_id_fkey FOREIGN KEY (uprawnienie_id) REFERENCES uprawnienie(id);


--
-- TOC entry 3108 (class 2606 OID 9805785)
-- Name: uzytkownik uzytkownik_grupa_id_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY uzytkownik
    ADD CONSTRAINT uzytkownik_grupa_id_fkey FOREIGN KEY (grupa_id) REFERENCES grupa(id);


--
-- TOC entry 3101 (class 2606 OID 9805790)
-- Name: wiadomosc wiadomosc_c_poz_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY wiadomosc
    ADD CONSTRAINT wiadomosc_c_poz_fkey FOREIGN KEY (c_poz) REFERENCES pozycja(id);


--
-- TOC entry 3102 (class 2606 OID 9805795)
-- Name: wiadomosc wiadomosc_n_poz_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY wiadomosc
    ADD CONSTRAINT wiadomosc_n_poz_fkey FOREIGN KEY (n_poz) REFERENCES pozycja(id);


--
-- TOC entry 3103 (class 2606 OID 9805800)
-- Name: wiadomosc wiadomosc_o_poz_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY wiadomosc
    ADD CONSTRAINT wiadomosc_o_poz_fkey FOREIGN KEY (o_poz) REFERENCES pozycja(id);


--
-- TOC entry 3104 (class 2606 OID 9805805)
-- Name: wiadomosc wiadomosc_zdjecie_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY wiadomosc
    ADD CONSTRAINT wiadomosc_zdjecie_fkey FOREIGN KEY (zdjecie) REFERENCES zdjecie(id);


--
-- TOC entry 3109 (class 2606 OID 9805810)
-- Name: zlecenie_wyslane zlecenie_wyslane_nr_zlec_naszego_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY zlecenie_wyslane
    ADD CONSTRAINT zlecenie_wyslane_nr_zlec_naszego_fkey FOREIGN KEY (nr_zlec_naszego) REFERENCES public.zlecenie_trp(nr_zlec_naszego);


--
-- TOC entry 3110 (class 2606 OID 9805815)
-- Name: zlecenie_wyslane zlecenie_wyslane_wiadomosc_id_fkey; Type: FK CONSTRAINT; Schema: smartloc; Owner: rm
--

ALTER TABLE ONLY zlecenie_wyslane
    ADD CONSTRAINT zlecenie_wyslane_wiadomosc_id_fkey FOREIGN KEY (wiadomosc_id) REFERENCES wiadomosc(id);


--
-- TOC entry 3262 (class 0 OID 0)
-- Dependencies: 4
-- Name: smartloc; Type: ACL; Schema: -; Owner: rm
--

GRANT ALL ON SCHEMA smartloc TO pg;


SET search_path = public, pg_catalog;

--
-- TOC entry 3266 (class 0 OID 0)
-- Dependencies: 208
-- Name: adr_rozladunek; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE adr_rozladunek TO pg;


--
-- TOC entry 3267 (class 0 OID 0)
-- Dependencies: 209
-- Name: adr_zaladunek; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE adr_zaladunek TO pg;


--
-- TOC entry 3277 (class 0 OID 0)
-- Dependencies: 234
-- Name: enm_jezyk; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE enm_jezyk TO pg;


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 3283 (class 0 OID 0)
-- Dependencies: 264
-- Name: zlecenie_monitorowane; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE zlecenie_monitorowane TO pg;


SET search_path = public, pg_catalog;

--
-- TOC entry 3298 (class 0 OID 0)
-- Dependencies: 315
-- Name: sl_adres; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE sl_adres TO pg;


--
-- TOC entry 3299 (class 0 OID 0)
-- Dependencies: 317
-- Name: sl_kierowca; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE sl_kierowca TO pg;


--
-- TOC entry 3300 (class 0 OID 0)
-- Dependencies: 321
-- Name: sl_samochod; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE sl_samochod TO pg;


--
-- TOC entry 3301 (class 0 OID 0)
-- Dependencies: 322
-- Name: sl_zlecenie; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE sl_zlecenie TO pg;


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 3302 (class 0 OID 0)
-- Dependencies: 323
-- Name: pozycja; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE pozycja TO pg;


--
-- TOC entry 3303 (class 0 OID 0)
-- Dependencies: 324
-- Name: telefon_monitorowany; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE telefon_monitorowany TO pg;


--
-- TOC entry 3304 (class 0 OID 0)
-- Dependencies: 325
-- Name: wiadomosc; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE wiadomosc TO pg;


SET search_path = public, pg_catalog;

--
-- TOC entry 3305 (class 0 OID 0)
-- Dependencies: 326
-- Name: sl_samochod_zlecenie; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE sl_samochod_zlecenie TO pg;


--
-- TOC entry 3306 (class 0 OID 0)
-- Dependencies: 327
-- Name: sl_telefon; Type: ACL; Schema: public; Owner: rm
--

GRANT SELECT ON TABLE sl_telefon TO pg;


SET search_path = smartloc, pg_catalog;

--
-- TOC entry 3311 (class 0 OID 0)
-- Dependencies: 340
-- Name: geofencing; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE geofencing TO pg;


--
-- TOC entry 3313 (class 0 OID 0)
-- Dependencies: 341
-- Name: geofencing_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE geofencing_id_seq TO pg;


--
-- TOC entry 3314 (class 0 OID 0)
-- Dependencies: 342
-- Name: grupa; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE grupa TO pg;


--
-- TOC entry 3316 (class 0 OID 0)
-- Dependencies: 343
-- Name: grupa_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE grupa_id_seq TO pg;


--
-- TOC entry 3317 (class 0 OID 0)
-- Dependencies: 344
-- Name: grupa_uprawnienie; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE grupa_uprawnienie TO pg;


--
-- TOC entry 3318 (class 0 OID 0)
-- Dependencies: 345
-- Name: kolor_motyw; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE kolor_motyw TO pg;


--
-- TOC entry 3320 (class 0 OID 0)
-- Dependencies: 346
-- Name: kolor_motyw_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE kolor_motyw_id_seq TO pg;


--
-- TOC entry 3322 (class 0 OID 0)
-- Dependencies: 347
-- Name: pozycja_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE pozycja_id_seq TO pg;


--
-- TOC entry 3323 (class 0 OID 0)
-- Dependencies: 348
-- Name: sms_braki; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE sms_braki TO pg;


--
-- TOC entry 3325 (class 0 OID 0)
-- Dependencies: 349
-- Name: sms_braki_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE sms_braki_id_seq TO pg;


--
-- TOC entry 3326 (class 0 OID 0)
-- Dependencies: 350
-- Name: uprawnienie; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE uprawnienie TO pg;


--
-- TOC entry 3328 (class 0 OID 0)
-- Dependencies: 351
-- Name: uprawnienie_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE uprawnienie_id_seq TO pg;


--
-- TOC entry 3329 (class 0 OID 0)
-- Dependencies: 352
-- Name: uzytkownik; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE uzytkownik TO pg;


--
-- TOC entry 3331 (class 0 OID 0)
-- Dependencies: 353
-- Name: uzytkownik_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE uzytkownik_id_seq TO pg;


--
-- TOC entry 3333 (class 0 OID 0)
-- Dependencies: 354
-- Name: wiadomosc_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE wiadomosc_id_seq TO pg;


--
-- TOC entry 3334 (class 0 OID 0)
-- Dependencies: 355
-- Name: zdjecie; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE zdjecie TO pg;


--
-- TOC entry 3336 (class 0 OID 0)
-- Dependencies: 356
-- Name: zdjecie_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE zdjecie_id_seq TO pg;


--
-- TOC entry 3337 (class 0 OID 0)
-- Dependencies: 357
-- Name: zlecenie_wyslane; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE zlecenie_wyslane TO pg;


--
-- TOC entry 3339 (class 0 OID 0)
-- Dependencies: 358
-- Name: zlecenie_wyslane_id_seq; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON SEQUENCE zlecenie_wyslane_id_seq TO pg;


--
-- TOC entry 3340 (class 0 OID 0)
-- Dependencies: 359
-- Name: zmienne_globalne; Type: ACL; Schema: smartloc; Owner: rm
--

GRANT ALL ON TABLE zmienne_globalne TO pg;


-- Completed on 2023-08-21 14:28:34

--
-- PostgreSQL database dump complete
--

