-- poi's frontend serves planners, analysts and admins. Everyone holds poi's
-- member role, for sgt's BFF to read their tasks, and it does not open poi.
INSERT INTO client_launch_roles (client_registration_id, role_id) VALUES
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a04'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a05'),
    ('d4a3b9f5-6eaf-4f4b-9dc5-3a7c8e9fab03', 'c3f2a8e4-5d9f-4e3a-8cb4-2f6b7d8e9a06');
