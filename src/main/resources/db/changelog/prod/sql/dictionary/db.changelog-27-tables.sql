CREATE TABLE public.dictionary_enm_formprint (
id SERIAL PRIMARY KEY,
name VARCHAR(30) NOT NULL,
CONSTRAINT "uniq_name" UNIQUE (name));

CREATE TABLE public.dictionary_enm_formprint_field (
id SERIAL PRIMARY KEY,
formprint_id INTEGER NOT NULL REFERENCES dictionary_enm_formprint,
name VARCHAR NOT NULL,
CONSTRAINT "uniq_formprintid_name" UNIQUE(formprint_id,name));

CREATE TABLE public.dictionary_text (
id SERIAL PRIMARY KEY,
text_pl VARCHAR NOT NULL,
text_en VARCHAR NOT NULL,
CONSTRAINT "uniq_textpl" UNIQUE(text_pl),
CONSTRAINT "uniq_texten" UNIQUE(text_en));

CREATE TABLE public.dictionary_formprint_text_fixed (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER NOT NULL REFERENCES dictionary_text,
formprint_field_id INTEGER NOT NULL REFERENCES dictionary_enm_formprint_field,
CONSTRAINT "uniq_dictionarytextid_formprintfieldid" UNIQUE(dictionary_text_id,formprint_field_id));

CREATE TABLE public.dictionary_formprint_text_variable (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER NOT NULL REFERENCES dictionary_text,
formprint_field_id INTEGER NOT NULL REFERENCES dictionary_enm_formprint_field,
customer_id INTEGER REFERENCES public.klient,
CONSTRAINT "uniq_dictionarytextid_formprintfieldid_customerid" UNIQUE(dictionary_text_id,formprint_field_id,customer_id));

CREATE TABLE public.dictionary_ordertrp_extra_page (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER NOT NULL REFERENCES dictionary_text,
customer_id INTEGER REFERENCES public.klient,
CONSTRAINT "uniq_dictionarytextid_customerid" UNIQUE(dictionary_text_id,customer_id));

CREATE TABLE public.dictionary_inv_entry_sale (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER UNIQUE NOT NULL REFERENCES dictionary_text,
account_assign VARCHAR NOT NULL,
CONSTRAINT "uniq_dictionarytextid_accountassign_sale" UNIQUE(dictionary_text_id,account_assign));

CREATE TABLE public.dictionary_inv_entry_cost (
id SERIAL PRIMARY KEY,
dictionary_text_id INTEGER UNIQUE NOT NULL REFERENCES dictionary_text,
account_assign VARCHAR NOT NULL,
CONSTRAINT "uniq_dictionarytextid_accountassign_cost" UNIQUE(dictionary_text_id,account_assign));
