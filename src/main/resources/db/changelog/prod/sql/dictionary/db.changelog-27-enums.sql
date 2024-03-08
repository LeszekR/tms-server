BEGIN;

ALTER SEQUENCE public.dictionary_enm_formprint_id_seq RESTART 1 CACHE 1;
ALTER SEQUENCE public.dictionary_enm_formprint_field_id_seq RESTART 1 CACHE 1;

INSERT INTO dictionary_enm_formprint (name) VALUES ('customer');
INSERT INTO dictionary_enm_formprint (name) VALUES ('order-trp');
INSERT INTO dictionary_enm_formprint (name) VALUES ('order-trp-from-customer');
INSERT INTO dictionary_enm_formprint (name) VALUES ('order-trp-for-carrier');
INSERT INTO dictionary_enm_formprint (name) VALUES ('order-trp-confirmation');
INSERT INTO dictionary_enm_formprint (name) VALUES ('poi');
INSERT INTO dictionary_enm_formprint (name) VALUES ('mail');
INSERT INTO dictionary_enm_formprint (name) VALUES ('invoice-sale');
INSERT INTO dictionary_enm_formprint (name) VALUES ('invoice-cost');
INSERT INTO dictionary_enm_formprint (name) VALUES ('payment-demand');

INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (1,'customer-remarks-for-carrier');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (4,'trp-conditions-for-carrier');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (5,'trp-conditions-for-customer');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (4,'trp-payment-conditions');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (7,'mail-title');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (7,'mail-content');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (2,'trp-remarks-for-our-staff');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (5,'trp-remarks-on-confirmaton-for-customer');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (3,'trp-remarks-from-customer');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (4,'trp-remarks-for-carrier');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (6,'poi-cargo-description');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (6,'poi-remarks-for-carrier');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (8,'invoice-sale-entry');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (8,'invoice-sale-entry-multitransport');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (9,'invoice-cost-entry');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (10,'payment-demand-1');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (10,'payment-demand-2');
INSERT INTO dictionary_enm_formprint_field (formprint_id,name) VALUES (10,'payment-demand-3');

COMMIT;
