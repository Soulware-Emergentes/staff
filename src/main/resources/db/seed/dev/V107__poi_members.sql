-- Everyone in the organization may have tasks planned for them in poi. poi
-- defines a member role for that, held through a group every person belongs
-- to, the way a directory's Domain Users holds every account.
-- sgt's BFF may ask for a token addressed to poi, acting as a member, to list
-- the tasks of the person signed in.
INSERT INTO api_roles (id, resource_id, value, description) VALUES
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a08', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02', 'member', 'May have tasks assigned');

INSERT INTO groups (id, name, description) VALUES
    ('a1f0e6c2-3b7d-4c1e-8a92-0d4f5b6c7e06', 'Everyone', 'Every person in the organization');

INSERT INTO group_members (group_id, person_id)
SELECT 'a1f0e6c2-3b7d-4c1e-8a92-0d4f5b6c7e06', id FROM people;

INSERT INTO role_assignments (role_id, group_id) VALUES
    ('c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a08', 'a1f0e6c2-3b7d-4c1e-8a92-0d4f5b6c7e06');

INSERT INTO client_resources (client_registration_id, resource_id) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab01', 'b2e1f7d3-4c8e-4d2f-9ba3-1e5a6c7d8f02');
