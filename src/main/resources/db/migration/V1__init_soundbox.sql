CREATE TABLE merchants (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(120) NOT NULL,
    auth_token_hash CHAR(64) NOT NULL,
    audio_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    path_a_voice_note_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    preferred_currency ENUM('USD', 'KHR', 'BOTH') NOT NULL DEFAULT 'BOTH',
    status ENUM('ACTIVE', 'SUSPENDED') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE telegram_accounts (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    label VARCHAR(64) NOT NULL,
    phone_masked VARCHAR(32) NOT NULL,
    tdlib_db_path VARCHAR(255) NOT NULL,
    proxy_tag VARCHAR(64) NULL,
    status ENUM('ACTIVE', 'COOLDOWN', 'AUTH_REQUIRED', 'BANNED') NOT NULL DEFAULT 'AUTH_REQUIRED',
    flood_wait_until TIMESTAMP NULL,
    last_error VARCHAR(255) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE merchant_groups (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    merchant_id BIGINT UNSIGNED NOT NULL,
    telegram_account_id BIGINT UNSIGNED NOT NULL,
    telegram_chat_id BIGINT NOT NULL,
    expected_bot_sender_id BIGINT NOT NULL,
    group_title VARCHAR(160) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_chat_id (telegram_chat_id),
    CONSTRAINT fk_mg_merchant FOREIGN KEY (merchant_id) REFERENCES merchants(id),
    CONSTRAINT fk_mg_account FOREIGN KEY (telegram_account_id) REFERENCES telegram_accounts(id)
);

CREATE TABLE payment_transactions (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    merchant_group_id BIGINT UNSIGNED NOT NULL,
    telegram_chat_id BIGINT NOT NULL,
    telegram_message_id BIGINT NOT NULL,
    sender_id BIGINT NOT NULL,
    amount DECIMAL(14, 2) NOT NULL,
    currency ENUM('USD', 'KHR') NOT NULL,
    raw_text TEXT NOT NULL,
    spoken_phrase VARCHAR(255) NOT NULL,
    announcement_status ENUM('PENDING', 'PLAYED', 'FAILED', 'DUPLICATE') NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_chat_message (telegram_chat_id, telegram_message_id),
    INDEX idx_merchant_group_created (merchant_group_id, created_at),
    CONSTRAINT fk_tx_group FOREIGN KEY (merchant_group_id) REFERENCES merchant_groups(id)
);

CREATE TABLE tts_audio_cache (
    cache_key CHAR(64) PRIMARY KEY,
    phrase VARCHAR(255) NOT NULL,
    mime_type VARCHAR(40) NOT NULL,
    storage_path VARCHAR(255) NOT NULL,
    size_bytes INT UNSIGNED NOT NULL,
    hit_count INT UNSIGNED NOT NULL DEFAULT 0,
    last_used_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);