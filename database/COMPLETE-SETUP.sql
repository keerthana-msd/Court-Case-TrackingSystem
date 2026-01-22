-- ========================================
-- Court Case Tracking System - Complete Database Setup
-- Run this ONE file to setup everything
-- ========================================

-- Create database
CREATE DATABASE IF NOT EXISTS court_case_db;
USE court_case_db;

-- ========================================
-- TABLE: users
-- ========================================
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('ADMIN', 'JUDGE', 'CLERK', 'LAWYER', 'CITIZEN') NOT NULL,
    phone VARCHAR(20),
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ========================================
-- TABLE: cases
-- ========================================
CREATE TABLE IF NOT EXISTS cases (
    case_id INT AUTO_INCREMENT PRIMARY KEY,
    case_number VARCHAR(50) UNIQUE NOT NULL,
    case_type ENUM('CIVIL', 'CRIMINAL') NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    plaintiff VARCHAR(100) NOT NULL,
    defendant VARCHAR(100) NOT NULL,
    plaintiff_lawyer VARCHAR(100),
    defendant_lawyer VARCHAR(100),
    judge_id INT,
    status ENUM('FILED', 'HEARING', 'EVIDENCE', 'JUDGMENT', 'CLOSED') DEFAULT 'FILED',
    priority ENUM('LOW', 'MEDIUM', 'HIGH') DEFAULT 'MEDIUM',
    filing_date DATE NOT NULL,
    next_hearing_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (judge_id) REFERENCES users(user_id)
);

-- ========================================
-- TABLE: hearings
-- ========================================
CREATE TABLE IF NOT EXISTS hearings (
    hearing_id INT AUTO_INCREMENT PRIMARY KEY,
    case_id INT NOT NULL,
    hearing_date DATE NOT NULL,
    hearing_time TIME NOT NULL,
    courtroom VARCHAR(50),
    status ENUM('SCHEDULED', 'COMPLETED', 'POSTPONED', 'CANCELLED') DEFAULT 'SCHEDULED',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (case_id) REFERENCES cases(case_id) ON DELETE CASCADE
);

-- ========================================
-- TABLE: documents
-- ========================================
CREATE TABLE IF NOT EXISTS documents (
    document_id INT AUTO_INCREMENT PRIMARY KEY,
    case_id INT NOT NULL,
    document_name VARCHAR(255) NOT NULL,
    document_type VARCHAR(100),
    file_path VARCHAR(500),
    file_size BIGINT DEFAULT 0,
    uploaded_by INT,
    upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (case_id) REFERENCES cases(case_id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES users(user_id)
);

-- ========================================
-- TABLE: judgments
-- ========================================
CREATE TABLE IF NOT EXISTS judgments (
    judgment_id INT AUTO_INCREMENT PRIMARY KEY,
    case_id INT NOT NULL,
    judge_id INT NOT NULL,
    judgment_text TEXT NOT NULL,
    verdict VARCHAR(50),
    penalties TEXT,
    judgment_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (case_id) REFERENCES cases(case_id) ON DELETE CASCADE,
    FOREIGN KEY (judge_id) REFERENCES users(user_id)
);

-- ========================================
-- TABLE: activity_logs (Enhanced Feature)
-- ========================================
CREATE TABLE IF NOT EXISTS activity_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    username VARCHAR(50) NOT NULL,
    action VARCHAR(100) NOT NULL,
    details TEXT,
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_created_at (created_at),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ========================================
-- TABLE: notifications (Enhanced Feature)
-- ========================================
CREATE TABLE IF NOT EXISTS notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'INFO',
    is_read BOOLEAN DEFAULT FALSE,
    related_case_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_is_read (is_read),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (related_case_id) REFERENCES cases(case_id) ON DELETE CASCADE
);

-- ========================================
-- TABLE: case_history (Enhanced Feature)
-- ========================================
CREATE TABLE IF NOT EXISTS case_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    case_id INT NOT NULL,
    action VARCHAR(100) NOT NULL,
    description TEXT,
    performed_by INT NOT NULL,
    performed_by_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_case_id (case_id),
    FOREIGN KEY (case_id) REFERENCES cases(case_id) ON DELETE CASCADE,
    FOREIGN KEY (performed_by) REFERENCES users(user_id)
);

-- ========================================
-- INDEXES for Performance
-- ========================================
CREATE INDEX IF NOT EXISTS idx_case_status ON cases(status);
CREATE INDEX IF NOT EXISTS idx_case_priority ON cases(priority);
CREATE INDEX IF NOT EXISTS idx_case_filing_date ON cases(filing_date);
CREATE INDEX IF NOT EXISTS idx_hearing_date ON hearings(hearing_date);
CREATE INDEX IF NOT EXISTS idx_hearing_status ON hearings(status);

-- ========================================
-- INSERT DEMO USERS WITH COMPLETE CREDENTIALS
-- ========================================
INSERT INTO users (username, password, email, full_name, role, phone) VALUES
-- System Administrator
('admin', 'admin123', 'admin@court.gov', 'System Administrator', 'ADMIN', '+1-555-0001'),

-- Judges
('judge1', 'judge123', 'judge1@court.gov', 'Judge Smith', 'JUDGE', '+1-555-0002'),
('judge2', 'judge123', 'judge2@court.gov', 'Judge Johnson', 'JUDGE', '+1-555-0003'),
('kiran', 'judge123', 'kiran@court.gov', 'Judge Kiran', 'JUDGE', '+1-555-0004'),

-- Court Staff
('clerk1', 'clerk123', 'clerk1@court.gov', 'John Clerk', 'CLERK', '+1-555-0005'),
('clerk2', 'clerk123', 'clerk2@court.gov', 'Jane Clerk', 'CLERK', '+1-555-0006'),
('monish', 'clerk123', 'monish@court.gov', 'Monish Patel', 'CLERK', '+1-555-0007'),

-- Lawyers
('lawyer1', 'lawyer123', 'lawyer1@lawfirm.com', 'Attorney Williams', 'LAWYER', '+1-555-0008'),
('lawyer2', 'lawyer123', 'lawyer2@lawfirm.com', 'Attorney Brown', 'LAWYER', '+1-555-0009'),
('priya', 'lawyer123', 'priya@lawfirm.com', 'Priya Nair', 'LAWYER', '+1-555-0010'),
('karthi', 'lawyer123', 'karthi@lawfirm.com', 'Karthi Kumar', 'LAWYER', '+1-555-0011'),
('neha', 'lawyer123', 'neha@lawfirm.com', 'Neha Singh', 'LAWYER', '+1-555-0012'),

-- Citizens
('citizen1', 'citizen123', 'citizen1@email.com', 'John Citizen', 'CITIZEN', '+1-555-0013'),
('citizen2', 'citizen123', 'citizen2@email.com', 'Jane Citizen', 'CITIZEN', '+1-555-0014'),
('keerthana', 'citizen123', 'keerthana@email.com', 'Keerthana Sharma', 'CITIZEN', '+1-555-0015'),
('kavya', 'citizen123', 'kavya@email.com', 'Kavya Reddy', 'CITIZEN', '+1-555-0016'),
('divya', 'citizen123', 'divya@email.com', 'Divya Iyer', 'CITIZEN', '+1-555-0017'),
('rafik', 'citizen123', 'rafik@email.com', 'Rafik Ahmed', 'CITIZEN', '+1-555-0018'),
('firose', 'citizen123', 'firose@email.com', 'Firose Khan', 'CITIZEN', '+1-555-0019'),
('yashu', 'citizen123', 'yashu@email.com', 'Yashu Agarwal', 'CITIZEN', '+1-555-0020'),
('keerthanasp', 'citizen123', 'keerthanasp@email.com', 'Keerthana S P', 'CITIZEN', '+1-555-0021')
ON DUPLICATE KEY UPDATE username=username;

-- ========================================
-- INSERT DEMO CASES WITH PROPER LAWYER ASSIGNMENTS
-- ========================================
INSERT INTO cases (case_number, case_type, title, description, plaintiff, defendant, plaintiff_lawyer, defendant_lawyer, judge_id, status, priority, filing_date) VALUES
('CIV/2024/0001', 'CIVIL', 'Property Boundary Dispute', 'Dispute over property boundaries between neighboring landowners', 'John Doe', 'Jane Smith', 'Attorney Williams', 'Attorney Brown', 2, 'FILED', 'MEDIUM', '2024-01-15'),
('CRM/2024/0001', 'CRIMINAL', 'Theft Case', 'Alleged theft of personal property from residence', 'State Prosecutor', 'Robert Brown', NULL, 'Priya Nair', 2, 'HEARING', 'HIGH', '2024-01-20'),
('CIV/2024/0002', 'CIVIL', 'Contract Violation', 'Breach of service contract between business entities', 'ABC Corporation', 'XYZ Ltd', 'Karthi Kumar', 'Neha Singh', 3, 'EVIDENCE', 'LOW', '2024-02-01'),
('CIV/2024/0003', 'CIVIL', 'Employment Dispute', 'Wrongful termination and compensation claim', 'Keerthana Sharma', 'Tech Solutions Ltd', 'Attorney Williams', 'Attorney Brown', 4, 'JUDGMENT', 'MEDIUM', '2024-02-10'),
('CRM/2024/0002', 'CRIMINAL', 'Fraud Case', 'Financial fraud investigation and prosecution', 'State Prosecutor', 'Rafik Ahmed', NULL, 'Priya Nair', 3, 'CLOSED', 'HIGH', '2024-01-05'),
('CIV/2024/0004', 'CIVIL', 'Land Acquisition', 'Government land acquisition compensation case', 'Kavya Reddy', 'State Government', 'Karthi Kumar', 'Neha Singh', 2, 'HEARING', 'MEDIUM', '2024-02-15'),
('CIV/2024/0005', 'CIVIL', 'Insurance Claim', 'Insurance claim dispute for vehicle accident', 'Divya Iyer', 'Insurance Company', 'Attorney Williams', NULL, 4, 'FILED', 'LOW', '2024-02-20'),
('CRM/2024/0003', 'CRIMINAL', 'Assault Case', 'Physical assault incident investigation', 'State Prosecutor', 'Defendant X', NULL, 'Attorney Brown', 2, 'HEARING', 'HIGH', '2024-02-25'),
('CIV/2024/0006', 'CIVIL', 'Divorce Case', 'Mutual consent divorce proceedings', 'Firose Khan', 'Spouse Y', 'Priya Nair', 'Neha Singh', 3, 'EVIDENCE', 'MEDIUM', '2024-03-01'),
('CIV/2024/0007', 'CIVIL', 'Property Sale Dispute', 'Dispute over property sale agreement', 'Yashu Agarwal', 'Seller Z', 'Karthi Kumar', NULL, 4, 'FILED', 'LOW', '2024-03-05'),
('CRM/2024/0004', 'CRIMINAL', 'Drug Possession', 'Illegal drug possession case', 'State Prosecutor', 'Accused A', NULL, 'Attorney Williams', 2, 'HEARING', 'HIGH', '2024-03-10'),
('CIV/2024/0008', 'CIVIL', 'Tenant Dispute', 'Landlord-tenant rental dispute', 'Landlord B', 'Tenant C', 'Neha Singh', NULL, 3, 'FILED', 'MEDIUM', '2024-03-12'),
('CIV/2024/0009', 'CIVIL', 'Business Partnership', 'Partnership dissolution case', 'Partner D', 'Partner E', 'Priya Nair', 'Karthi Kumar', 4, 'EVIDENCE', 'MEDIUM', '2024-03-15')
ON DUPLICATE KEY UPDATE case_number=case_number;

-- ========================================
-- INSERT DEMO HEARINGS
-- ========================================
INSERT INTO hearings (case_id, hearing_date, hearing_time, courtroom, status, notes) VALUES
(1, '2024-03-15', '10:30:00', 'Court-1', 'SCHEDULED', 'Initial hearing for evidence presentation'),
(1, '2024-02-20', '14:00:00', 'Court-1', 'COMPLETED', 'Case registration and preliminary hearing'),
(2, '2024-03-20', '09:00:00', 'Court-2', 'SCHEDULED', 'Witness examination'),
(3, '2024-03-25', '11:00:00', 'Court-1', 'SCHEDULED', 'Contract review hearing'),
(4, '2024-03-10', '15:30:00', 'Court-3', 'COMPLETED', 'Final judgment delivered')
ON DUPLICATE KEY UPDATE hearing_id=hearing_id;

-- ========================================
-- SUCCESS MESSAGE
-- ========================================
SELECT 'Database setup completed successfully! All tables created and demo data inserted.' as Status;
SELECT 'Login Credentials:' as Info;
SELECT 'Admin: admin / admin123' as Admin_Login;
SELECT 'Judge Smith: judge1 / judge123' as Judge_Login_1;
SELECT 'Judge Johnson: judge2 / judge123' as Judge_Login_2;
SELECT 'Judge Kiran: kiran / judge123' as Judge_Login_3;
SELECT 'John Clerk: clerk1 / clerk123' as Clerk_Login_1;
SELECT 'Jane Clerk: clerk2 / clerk123' as Clerk_Login_2;
SELECT 'Monish Patel: monish / clerk123' as Clerk_Login_3;
SELECT 'Attorney Williams: lawyer1 / lawyer123' as Lawyer_Login_1;
SELECT 'Attorney Brown: lawyer2 / lawyer123' as Lawyer_Login_2;
SELECT 'Priya Nair: priya / lawyer123' as Lawyer_Login_3;
SELECT 'Karthi Kumar: karthi / lawyer123' as Lawyer_Login_4;
SELECT 'Neha Singh: neha / lawyer123' as Lawyer_Login_5;
SELECT 'John Citizen: citizen1 / citizen123' as Citizen_Login_1;
SELECT 'Jane Citizen: citizen2 / citizen123' as Citizen_Login_2;
SELECT 'Keerthana Sharma: keerthana / citizen123' as Citizen_Login_3;
SELECT 'Kavya Reddy: kavya / citizen123' as Citizen_Login_4;
SELECT 'Divya Iyer: divya / citizen123' as Citizen_Login_5;
SELECT 'Rafik Ahmed: rafik / citizen123' as Citizen_Login_6;
SELECT 'Firose Khan: firose / citizen123' as Citizen_Login_7;
SELECT 'Yashu Agarwal: yashu / citizen123' as Citizen_Login_8;
SELECT 'Keerthana S P: keerthanasp / citizen123' as Citizen_Login_9;
