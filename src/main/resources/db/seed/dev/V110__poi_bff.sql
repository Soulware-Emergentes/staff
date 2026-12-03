-- poi's frontend is served by its BFF, like sgt's: a confidential client that
-- logs people into poi's API and renews their tokens, so the browser holds only a
-- session cookie. It replaces the public client poi's Angular app was going to
-- be. Its secret is poi-bff-dev-secret, stored as its BCrypt hash. The app stays
-- on the port next to sgt's, where ng serve proxies the callback to the BFF.
UPDATE client_registrations
SET client_id = 'poi-bff-dev',
    kind = 'CONFIDENTIAL',
    secret_hash = '$2b$10$duIV2s7Ln8gAfFymMKIb6eSA8ISHTOpr/tn4iP3/iALzaiHOzpBfu'
WHERE id = 'd4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03';

INSERT INTO client_grant_types (client_registration_id, grant_type) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'REFRESH_TOKEN');

UPDATE client_redirect_uris
SET uri = 'http://localhost:4201/bff/callback'
WHERE client_registration_id = 'd4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03'
    AND kind = 'LOGIN';
