ROLLBACK;
BEGIN;

DROP TABLE IF EXISTS  public.dictionary_inv_entry_cost ;
DROP TABLE IF EXISTS  public.dictionary_inv_entry_sale ;
DROP TABLE IF EXISTS  public.dictionary_inv_entry_category ;
DROP TABLE IF EXISTS  public.dictionary_ordertrp_extra_page ;
DROP TABLE IF EXISTS  public.dictionary_formprint_text_variable ;
DROP TABLE IF EXISTS  public.dictionary_formprint_text_fixed ;
DROP TABLE IF EXISTS  public.dictionary_text ;
DROP FUNCTION IF EXISTS public.dictionary_text_md5(VARCHAR) ;
DROP TABLE IF EXISTS  public.dictionary_enm_formprint_field_ingredient ;
DROP TABLE IF EXISTS  public.dictionary_enm_formprint_field ;
DROP TABLE IF EXISTS  public.dictionary_enm_formprint ;


CREATE OR REPLACE FUNCTION public.dictionary_text_md5 () RETURNS trigger AS
$body$
BEGIN
  NEW.md5_pl = md5(NEW.text_pl);
  NEW.md5_en = md5(NEW.text_en);
  RETURN NEW;
END;
$body$
LANGUAGE 'plpgsql'
VOLATILE
CALLED ON NULL INPUT
SECURITY INVOKER
PARALLEL UNSAFE
COST 100;

CREATE TABLE public.dictionary_enm_formprint (
id SERIAL PRIMARY KEY,
name VARCHAR(30) NOT NULL,
CONSTRAINT "uniq_name" UNIQUE (name));

CREATE TABLE public.dictionary_enm_formprint_field (
id SERIAL PRIMARY KEY,
formprint_id INTEGER NOT NULL REFERENCES dictionary_enm_formprint,
name VARCHAR NOT NULL,
CONSTRAINT "uniq_formprint_name" UNIQUE(formprint_id,name));

CREATE TABLE public.dictionary_enm_formprint_field_ingredient (
id SERIAL PRIMARY KEY,
formprint_field_id INTEGER NOT NULL REFERENCES dictionary_enm_formprint_field,
name VARCHAR NOT NULL,
CONSTRAINT "uniq_ingredientname" UNIQUE(name));

CREATE TABLE public.dictionary_text (
id SERIAL PRIMARY KEY,
text_pl VARCHAR NOT NULL,
text_en VARCHAR NOT NULL,
md5_pl UUID NOT NULL,
md5_en UUID NOT NULL,
CONSTRAINT uniq_textpl UNIQUE(md5_pl),
CONSTRAINT uniq_texten UNIQUE(md5_en));

CREATE TRIGGER dictionary_text_tr
  BEFORE INSERT OR UPDATE
  ON public.dictionary_text

FOR EACH ROW
  EXECUTE PROCEDURE public.dictionary_text_md5();

CREATE TABLE public.dictionary_formprint_text_fixed (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER NOT NULL REFERENCES dictionary_text,
formprint_field_id INTEGER NOT NULL REFERENCES dictionary_enm_formprint_field,
CONSTRAINT "uniq_textfixed" UNIQUE(dictionary_text_id),
CONSTRAINT "uniq_text_field" UNIQUE(dictionary_text_id,formprint_field_id));

-- ingredient DEFAULT 0, customer_id DEFAULT 0 : for uniq_text_field_customer to properly compare nulls, and prevent identical entries
CREATE TABLE public.dictionary_formprint_text_variable (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER NOT NULL REFERENCES dictionary_text,
formprint_field_id INTEGER NOT NULL REFERENCES dictionary_enm_formprint_field,
formprint_field_ingredient_id INTEGER DEFAULT 0 REFERENCES dictionary_enm_formprint_field_ingredient,
customer_id INTEGER DEFAULT 0 REFERENCES public.klient,
CONSTRAINT "uniq_textvariable" UNIQUE(dictionary_text_id),
CONSTRAINT "uniq_text_field_ingredient_customer" UNIQUE(dictionary_text_id,formprint_field_id,formprint_field_ingredient_id,customer_id));

CREATE TABLE public.dictionary_ordertrp_extra_page (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER NOT NULL REFERENCES dictionary_text,
customer_id INTEGER REFERENCES public.klient,
formprint_field_ingredient_id INTEGER DEFAULT 0 REFERENCES dictionary_enm_formprint_field_ingredient,
CONSTRAINT "uniq_text_customer_ingredient" UNIQUE(dictionary_text_id,customer_id,formprint_field_ingredient_id));

CREATE TABLE public.dictionary_inv_entry_category (
id SERIAL PRIMARY KEY,
name VARCHAR(40) NOT NULL,
is_sale BOOLEAN NOT NULL,
account_assign VARCHAR NOT NULL,
CONSTRAINT "uniq_categoryname" UNIQUE (name));

CREATE TABLE public.dictionary_inv_entry_sale (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER UNIQUE NOT NULL REFERENCES dictionary_text,
inv_entry_category_id INTEGER NOT NULL REFERENCES dictionary_inv_entry_category,
CONSTRAINT "uniq_inventrysale" UNIQUE(dictionary_text_id),
CONSTRAINT "uniq_text_category_sale" UNIQUE(dictionary_text_id,inv_entry_category_id));

CREATE TABLE public.dictionary_inv_entry_cost (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER UNIQUE NOT NULL REFERENCES dictionary_text,
inv_entry_category_id INTEGER NOT NULL REFERENCES dictionary_inv_entry_category,
CONSTRAINT "uniq_inventrycost" UNIQUE(dictionary_text_id),
CONSTRAINT "uniq_text_category_cost" UNIQUE(dictionary_text_id,inv_entry_category_id));


COMMIT;