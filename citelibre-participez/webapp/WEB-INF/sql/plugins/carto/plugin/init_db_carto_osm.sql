-- liquibase formatted sql
-- changeset citelibre:init_db_carto_osm.sql
-- preconditions onFail:MARK_RAN onError:WARN
-- comment: OpenStreetMap refuses the map tiles (403) to a site that sends no Referer. Only the address of the site is sent, not the page.
UPDATE core_admin_security_header SET value='strict-origin-when-cross-origin' WHERE name='Referrer-Policy' AND value='no-referrer';
UPDATE carto_basemap SET url='https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png' WHERE url='http://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
