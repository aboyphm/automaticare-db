-- Seed: Dummy Admin User
INSERT INTO users (phone, name, email, role)
VALUES ('6287881629668', 'Pebry Harnelfi Mirza', 'pebryhm@gmail.com', 'Admin')
ON CONFLICT (phone) DO NOTHING;
