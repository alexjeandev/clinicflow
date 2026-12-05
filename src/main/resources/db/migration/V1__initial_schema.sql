CREATE TABLE appointments(
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    patient_name VARCHAR(150) NOT NULL
        CONSTRAINT chk_patient_name CHECK (length(trim(patient_name)) > 0),
    date_time_start TIMESTAMP NOT NULL,
    date_time_end TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'SCHEDULED'
        CONSTRAINT chk_status CHECK ( status IN ('SCHEDULED', 'COMPLETED', 'CANCELLED' )),
    amount_earned NUMERIC(10,2),
    completed_date DATE,
    CONSTRAINT chk_end_after_start CHECK (date_time_end > date_time_start),
    CONSTRAINT chk_amount_earned CHECK (amount_earned >= 0),
    CONSTRAINT chk_completion_details CHECK (
        (status = 'COMPLETED'
             AND amount_earned IS NOT NULL
             AND completed_date IS NOT NULL )

        OR
        (status = 'SCHEDULED'
             AND amount_earned IS NULL
             AND completed_date IS NULL )
        OR
        (status = 'CANCELLED'
            AND amount_earned IS NULL
            AND completed_date IS NULL )
        ),
    CONSTRAINT excl_appointment_overlap
    EXCLUDE USING gist (
        tsrange(date_time_start, date_time_end, '[)') WITH &&
    )
    WHERE (status <> 'CANCELLED')

);



CREATE TABLE users (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    username VARCHAR(100) NOT NULL UNIQUE
                   CONSTRAINT chk_username CHECK (length(trim(username)) > 0),
    password_hash VARCHAR(255) NOT NULL
                   CONSTRAINT chk_password_hash CHECK (length(trim(password_hash)) > 0),
    role VARCHAR(50) NOT NULL
                   CONSTRAINT chk_role_assigned CHECK ( role in ('ADMIN', 'FRONT_DESK') )
);