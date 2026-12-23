-- Fake/Mock Schema for ECE4307 Case 11: National Telemedicine Platform
-- No real patient data (PHI) is used.

CREATE TABLE IF NOT EXISTS patients (
    id SERIAL PRIMARY KEY,
    patient_code VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    age INT NOT NULL
);

CREATE TABLE IF NOT EXISTS appointments (
    id SERIAL PRIMARY KEY,
    patient_code VARCHAR(20) NOT NULL,
    doctor_name VARCHAR(100) NOT NULL,
    scheduled_at VARCHAR(50) NOT NULL,
    room_id VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'scheduled'
);

CREATE TABLE IF NOT EXISTS prescriptions (
    id SERIAL PRIMARY KEY,
    patient_code VARCHAR(20) NOT NULL,
    medication VARCHAR(100) NOT NULL,
    dosage VARCHAR(50) NOT NULL,
    issued_by VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS vital_readings (
    id SERIAL PRIMARY KEY,
    patient_code VARCHAR(20) NOT NULL,
    heart_rate INT NOT NULL,
    glucose_mg_dl INT NOT NULL,
    alert_triggered BOOLEAN DEFAULT FALSE,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO patients (patient_code, full_name, age) VALUES
('PAT-1001', 'Mock Patient A', 34),
('PAT-1002', 'Mock Patient B', 58)
ON CONFLICT (patient_code) DO NOTHING;

INSERT INTO prescriptions (patient_code, medication, dosage, issued_by) VALUES
('PAT-1001', 'Amoxicillin (Mock)', '500mg twice daily', 'Dr. Demo Smith'),
('PAT-1002', 'Metformin (Mock)', '500mg once daily', 'Dr. Demo Smith');
