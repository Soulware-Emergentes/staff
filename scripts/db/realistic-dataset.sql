-- Everything staff holds for the platform to run, for an empty, migrated staff
-- database with no seed: the applications and their APIs, with the roles and
-- scopes each defines; the clients that log people in or call on their own
-- behalf; the people, their groups, and the roles those groups hold.
--
-- The APIs and clients keep the identifiers the deployed services are
-- configured with (sgt-api-dev, sgt-bff-dev, ...). The clients that log people
-- in are the ones running on localhost, where the hub opens them. Client secrets are stored as BCrypt hashes of sgt-bff-dev-secret,
-- sgt-service-dev-secret and poi-bff-dev-secret: each BFF's and sgt's own
-- configured secret must be that one. Each person has their own password,
-- stored as its BCrypt hash; the passwords are handed out apart from this file.
BEGIN;

-- The systems, and the APIs tokens are issued for.
INSERT INTO applications (id, name) VALUES
    ('a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f01', 'SGT'),
    ('a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f02', 'POI'),
    ('a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f03', 'Staff directory'),
    ('a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f04', 'Beneficiarios')
ON CONFLICT DO NOTHING;

INSERT INTO api_resources (id, identifier, application_id, environment) VALUES
    ('b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f01', 'sgt-api-dev', 'a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f01', 'dev'),
    ('b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'poi-api-dev', 'a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f02', 'dev'),
    ('b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f03', 'staff-directory-api-dev', 'a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f03', 'dev'),
    ('b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f04', 'beneficiarios-api-dev', 'a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f04', 'dev')
ON CONFLICT DO NOTHING;

-- The roles each API defines for people.
INSERT INTO api_roles (id, resource_id, value, description) VALUES
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a01', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f01', 'field-agent', 'Submits field sheets'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a02', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f01', 'general-management-assistant', 'Reviews field sheets'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a03', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f01', 'admin', 'Does anything in sgt'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a04', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'planner', 'Defines plans, objectives, activities, and tasks'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a05', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'analyst', 'Reads the plan''s progress'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a06', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'admin', 'Does anything in poi'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a07', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f04', 'field-agent', 'Looks up beneficiaries by document while registering plots'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a08', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'member', 'May have tasks assigned')
ON CONFLICT DO NOTHING;

-- The scopes each API defines for services calling it on their own behalf.
INSERT INTO api_scopes (id, resource_id, value, description) VALUES
    ('e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c01', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'tasks.read', 'Reads tasks'),
    ('e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c02', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'tasks.write', 'Registers, completes, reopens and relinks task deliveries'),
    ('e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c03', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f03', 'people.read', 'Reads people from the directory'),
    ('e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c04', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f04', 'beneficiaries.read', 'Reads beneficiaries from the registry')
ON CONFLICT DO NOTHING;

-- The clients. sgt's BFF logs people into sgt's API, and with the same login
-- gets their tokens for poi's API and the beneficiary registry; sgt's backend
-- calls poi, the directory and the registry on its own behalf; poi's BFF logs
-- people into poi's API.
INSERT INTO client_registrations (id, client_id, application_id, environment, kind, secret_hash, home_uri) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'sgt-bff-dev', 'a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f01', 'dev', 'CONFIDENTIAL', '$2b$10$L19S7Yg2p.kGS4mii3.ERukOCpnaQsrEI2VxPV6tKH0bnfO1vrOF2', 'http://localhost:4200/'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'sgt-service-dev', 'a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f01', 'dev', 'CONFIDENTIAL', '$2a$10$zlyeSuj4kr2vX6nJrfTNZOuk9GGVnPD/sfqY/S4Ff9i.Y6ir6EOTi', NULL),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'poi-bff-dev', 'a1d0e6c2-3b7d-4c1e-8a92-0d4b5c6e7f02', 'dev', 'CONFIDENTIAL', '$2b$10$duIV2s7Ln8gAfFymMKIb6eSA8ISHTOpr/tn4iP3/iALzaiHOzpBfu', 'http://localhost:4201/')
ON CONFLICT DO NOTHING;

INSERT INTO client_grant_types (client_registration_id, grant_type) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'AUTHORIZATION_CODE'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'REFRESH_TOKEN'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'CLIENT_CREDENTIALS'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'AUTHORIZATION_CODE'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'REFRESH_TOKEN')
ON CONFLICT DO NOTHING;

-- LOGIN is where a BFF receives the code after signing in, LOGOUT where it
-- lands after signing out, through ng serve's proxy.
INSERT INTO client_redirect_uris (client_registration_id, uri, kind) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'http://localhost:4200/bff/callback', 'LOGIN'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'http://localhost:4200/', 'LOGOUT'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'http://localhost:4201/bff/callback', 'LOGIN'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'http://localhost:4201/', 'LOGOUT')
ON CONFLICT DO NOTHING;

INSERT INTO client_resources (client_registration_id, resource_id) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f01'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f04'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f03'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f04'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02')
ON CONFLICT DO NOTHING;

INSERT INTO scope_grants (client_registration_id, scope_id) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c01'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c02'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c03'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab02', 'e5b4cafa-7fb0-4a5c-8ed6-4b8d9fab0c04')
ON CONFLICT DO NOTHING;

-- poi's frontend opens from the hub only for those who plan, analyse or
-- administer poi, not for every member.
INSERT INTO client_launch_roles (client_registration_id, role_id) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a04'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a05'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a06')
ON CONFLICT DO NOTHING;

-- The people: field agents who visit beneficiaries, submit field sheets and
-- carry out the plan's generic tasks, general management assistants who review
-- them and follow the plan in poi, and a software developer who administers sgt
-- and poi.
INSERT INTO people (id, username, display_name, job_title, department, password_hash) VALUES
    ('986010b9-b3dc-4fa5-b033-8a74ad4163c6', 'kccopa', 'Karina Ccopa', 'Field agent', 'Field operations', '$2b$10$Cvx1dsrg/skN9.GK9yQqRO4fAIUVZ/TXISPkWRWXFyLBtLOveBbS.'),
    ('f46347f6-0ff7-4952-921f-3850b3bddaf9', 'ehuamani', 'Edwin Huamaní', 'Field agent', 'Field operations', '$2b$10$Jlj40z7C7x5kcKSFHCNbXei7/xNxCpbJr/q0XiWFEO.WuE.s5Gxhi'),
    ('6eac5c04-3a89-45c3-badc-dcdf6d2436fa', 'smayta', 'Sonia Mayta', 'Field agent', 'Field operations', '$2b$10$bTGVr6KImc.uRLxCUCtuKerWFVZIUpL.2H3GnXzdXgSDpyjQNQwz6'),
    ('2144d438-ab7d-446c-9379-576c747ddfd1', 'pyupanqui', 'Percy Yupanqui', 'Field agent', 'Field operations', '$2b$10$3DMR2KtuEMIErLChC01KxOHIcysQ50Z6jFHNrlg.a7bPYobukS6Xm'),
    ('5ac1b2e3-2ff2-465e-b8c5-623d34783857', 'mticona', 'Milagros Ticona', 'Field agent', 'Field operations', '$2b$10$vjwJGUhaYzRc2YdY/7QYwu7DHSTG2ML/kJi92nqLj5k6lPb6dSjG.'),
    ('275f6444-ed99-44a6-974f-d34e21bd69c5', 'rcutipa', 'Rubén Cutipa', 'Field agent', 'Field operations', '$2b$10$fpBVRAOrRY1YZYSBsqxLq.QfnqdF1f7Q2r.cSeg1pP5sEFDL/pTJq'),
    ('5741f6d1-de2a-4854-ba46-8386b7468786', 'lhuillca', 'Luz Huillca', 'Field agent', 'Field operations', '$2b$10$MpoOT/0oajqOkHsDpAIqjenw.N4CuLFc3k5.ET0Y6HF6x9BHY6bnG'),
    ('ffff70ae-bffb-4261-9970-d87b945524ff', 'acahuana', 'Abel Cahuana', 'Field agent', 'Field operations', '$2b$10$oj6q5jpsG0nUo8/T3qbRvemGBv0OrZ0IQBVBmJjZ3xFPk56FGfmOW'),
    ('75b5376d-edcf-42e2-b52a-3ae46812aafd', 'vespinoza', 'Verónica Espinoza', 'General management assistant', 'General management office', '$2b$10$p2pOK.ileIkyZKTOGBITsOGp36nrogVHcdPTfQfrKq8ikxOxGp5DC'),
    ('3f475c76-1174-45bc-a1ab-262d118ebf37', 'jcardenas', 'Jorge Cárdenas', 'General management assistant', 'General management office', '$2b$10$ZvOKuJ.x6oD83HltfItf2uq9P8cvFcFcmCsxUKntCQBvH71sGkToq'),
    ('99d7b183-bcf3-489a-a6fe-32271ef34bce', 'pnunez', 'Patricia Núñez', 'General management assistant', 'General management office', '$2b$10$7k3c5rShTpsDXsXJEyB1jeMU3LhHixrHRq64yXBtU6IWlXXgLw416'),
    ('bb53de28-f1f0-4b60-8b3a-434722091e53', 'rquispe', 'Rosa Quispe', 'Field agent', 'Field operations', '$2b$10$8b5pafLyYW.dYgsuBCgZUe.bxBuUgAVYHC3zeOMcMoKZpKIkg0d3G'),
    ('e48d82bd-6c2d-41a1-81a3-4f8767fc9ebe', 'jmamani', 'Julio Mamani', 'Field agent', 'Field operations', '$2b$10$amcdVFm.5fYRmaYmLJAj8ecPt5PD.7.rnU.oZyvTHeWaLK0GX6qw.'),
    ('0f22b388-b6ea-402a-a566-af4daadb0e6a', 'ehuaman', 'Elena Huamán', 'Field agent', 'Field operations', '$2b$10$1K50jDJ/GXjVYIJRAhMCRukeVQ18uHowwE734qBZjxByy87V.Rba2'),
    ('c8566423-5a88-4a92-877c-7e7ca8f76d6c', 'fcondori', 'Fredy Condori', 'Field agent', 'Field operations', '$2b$10$TujpgDa8sbBpB9bSjlNdpeWdR7EXtEF8KF7zWEP5P5zvBOaGY2.D.'),
    ('dc5a2426-fdc0-47a7-a279-3e3b3ae8fca9', 'yccahuana', 'Yeni Ccahuana', 'Field agent', 'Field operations', '$2b$10$H.cLjV6SKzzcn2t69yLH2uHR2OGEg7GPPmd7Bjyyu2VqW7wLwGkvy'),
    ('c00a342b-0005-4861-9ff3-9eab0a6b2d1a', 'wtito', 'Wilber Tito', 'Field agent', 'Field operations', '$2b$10$uw2dolBTmCrbMVkB884C0.GpzjSVtmujKKtwGQuEHBOER0L0v4oDu'),
    ('0a9591e2-1080-4557-a045-cff07e1469d6', 'nchoque', 'Nancy Choque', 'Field agent', 'Field operations', '$2b$10$oSYMX5yb5fDs20.P9VJ0y.ou3bQ8Ie2HJR4kTYphphUeoBJQ35K7y'),
    ('8d54d053-87c3-4592-adf6-7636dc2edf49', 'hpari', 'Hugo Pari', 'Field agent', 'Field operations', '$2b$10$wMyqmZqJHd8fT565ZIbfnuRoz/q//oGWjZjvFPzqLKskJxq75vIc2'),
    ('136d3ec5-94d2-4109-8a2e-6d99115ca51c', 'mvilca', 'Marleni Vilca', 'Field agent', 'Field operations', '$2b$10$fgX4eK2CCK5JyHNk3hEKlOy3PZsEctCEbIM7HhoCj7/U2AVE2jGp.'),
    ('36b58879-51eb-494b-b700-3b4efe75e052', 'dhuarcaya', 'David Huarcaya', 'Field agent', 'Field operations', '$2b$10$F5Vh4YruhmmCLUd.g.kGjuDe6JIa57c20Ky.6U5Svl1eXvdbZJ.4S'),
    ('935e61b8-fe26-4319-a389-83fe7a56f056', 'lapaza', 'Lidia Apaza', 'Field agent', 'Field operations', '$2b$10$EVSm2UU.HLRYrpqzmiG4mOfoyScxET2LhYc74I7LSvyt1QwuP.Czu'),
    ('42cd17d2-02cd-4131-a732-cdc70737f533', 'aquispe', 'Alberto Quispe', 'Field agent', 'Field operations', '$2b$10$DVDLe3R9vqKhO2VS/SargOPadB2R34e71RkrewOjP1rB58gCy8Iga'),
    ('805747f4-a17f-446d-9f3e-a7de60010058', 'admin', 'Systems Administrator', 'Software developer', 'Information technology', '$2b$10$3NEFQrCyXcIARw998GuzruwK1Jqp7/9ze7pwQJMik5GOlc7ZD/yuu')
ON CONFLICT DO NOTHING;

-- Groups, filled by job the way a directory's dynamic groups are; Everyone
-- holds every person.
INSERT INTO groups (id, name, description) VALUES
    ('137a6d8f-82e5-42b5-9bf1-6d5ef5d71a56', 'Everyone', 'Every person in the organization'),
    ('d97a056d-9b6e-4dff-9659-6bb9c1271e68', 'SGT-Field-Agents', 'Field agents who submit field sheets in sgt'),
    ('e68e2856-0e1b-4748-b0ab-32cff99f81df', 'SGT-GM-Assistants', 'General management assistants who review field sheets in sgt'),
    ('f75a66c7-07e5-41ef-bbc3-b6097236ce3b', 'POI-Planners', 'People who define the operational plan in poi'),
    ('51d86364-a681-471e-90d6-fd8182e98e47', 'POI-Analysts', 'People who follow the plan''s progress in poi'),
    ('42e38c69-f436-4ac3-b712-8ecb1c55ec92', 'SGT-Developers', 'Developers who work on sgt')
ON CONFLICT DO NOTHING;

INSERT INTO group_members (group_id, person_id)
SELECT '137a6d8f-82e5-42b5-9bf1-6d5ef5d71a56', id FROM people
ON CONFLICT DO NOTHING;

INSERT INTO group_members (group_id, person_id)
SELECT g.id, p.id
FROM people p
JOIN (VALUES
    ('d97a056d-9b6e-4dff-9659-6bb9c1271e68'::uuid, 'Field agent'),
    ('e68e2856-0e1b-4748-b0ab-32cff99f81df'::uuid, 'General management assistant'),
    ('42e38c69-f436-4ac3-b712-8ecb1c55ec92'::uuid, 'Software developer')
) AS g (id, job_title) ON g.job_title = p.job_title
ON CONFLICT DO NOTHING;

-- Which group's members hold which role. Everyone may have tasks in poi. Field
-- agents submit field sheets and look beneficiaries up; assistants review them,
-- look beneficiaries up too, and read poi as analysts to check each sheet
-- against its follow-up. Developers hold every role in sgt and poi, so they
-- can act as anyone while working on either.
INSERT INTO role_assignments (role_id, group_id) VALUES
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a08', '137a6d8f-82e5-42b5-9bf1-6d5ef5d71a56'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a01', 'd97a056d-9b6e-4dff-9659-6bb9c1271e68'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a07', 'd97a056d-9b6e-4dff-9659-6bb9c1271e68'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a02', 'e68e2856-0e1b-4748-b0ab-32cff99f81df'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a07', 'e68e2856-0e1b-4748-b0ab-32cff99f81df'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a05', 'e68e2856-0e1b-4748-b0ab-32cff99f81df'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a04', 'f75a66c7-07e5-41ef-bbc3-b6097236ce3b'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a05', '51d86364-a681-471e-90d6-fd8182e98e47'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a01', '42e38c69-f436-4ac3-b712-8ecb1c55ec92'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a02', '42e38c69-f436-4ac3-b712-8ecb1c55ec92'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a03', '42e38c69-f436-4ac3-b712-8ecb1c55ec92'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a04', '42e38c69-f436-4ac3-b712-8ecb1c55ec92'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a05', '42e38c69-f436-4ac3-b712-8ecb1c55ec92'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a06', '42e38c69-f436-4ac3-b712-8ecb1c55ec92'),
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a07', '42e38c69-f436-4ac3-b712-8ecb1c55ec92')
ON CONFLICT DO NOTHING;

COMMIT;
