-- The roles that let a person open an application from the hub. An API may have
-- roles held for another application's sake, such as one everyone holds so a
-- backend may act for them, and those do not put this one on their hub. An
-- application listing none here opens for any role on the APIs it logs into.
CREATE TABLE client_launch_roles (
    client_registration_id UUID NOT NULL REFERENCES client_registrations (id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES api_roles (id) ON DELETE CASCADE,
    PRIMARY KEY (client_registration_id, role_id)
);
