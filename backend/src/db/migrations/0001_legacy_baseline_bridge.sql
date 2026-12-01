-- Bridge from the historical baseline 0000_cheerful_texas_twister.
--
-- Idempotent: every statement is skipped when its effect is already present, so this
-- migration is safe against (1) a fresh database that just ran 0000, (2) a database
-- at the replaced lineage head (old 0033_wild_johnny_blaze, where 0000 is skipped
-- because its journal timestamp is older than the newest applied migration), and
-- (3) a repeat run. Guards use information_schema checks executed through
-- PREPARE/EXECUTE, because MySQL has no ADD COLUMN/INDEX/CONSTRAINT IF NOT EXISTS.
-- audit_logs is created here too (identical to 0000) so old-lineage databases get it.
-- Seed rows are inserted only when the work area name is missing.
SET @jp_bridge_users_need_onboarding_copy = NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'intent') OR NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'onboarding_status');
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'intent'), 'ALTER TABLE `users` ADD `intent` enum(''seeker'',''employer'') DEFAULT ''seeker'' NOT NULL', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'onboarding_status'), 'ALTER TABLE `users` ADD `onboarding_status` enum(''completed'',''pending'') DEFAULT ''pending'' NOT NULL', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(@jp_bridge_users_need_onboarding_copy AND EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_onboarding'), 'UPDATE `users` u INNER JOIN `user_onboarding` uo ON u.`id` = uo.`user_id` SET u.`intent` = uo.`intent`, u.`onboarding_status` = uo.`status`', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_email_preferences' AND COLUMN_NAME = 'matched_candidates'), 'ALTER TABLE `user_email_preferences` ADD `matched_candidates` boolean DEFAULT true NOT NULL', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_email_preferences' AND COLUMN_NAME = 'job_seeker_unsubscribed'), 'ALTER TABLE `user_email_preferences` ADD `job_seeker_unsubscribed` boolean DEFAULT false NOT NULL', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_email_preferences' AND COLUMN_NAME = 'employer_unsubscribed'), 'ALTER TABLE `user_email_preferences` ADD `employer_unsubscribed` boolean DEFAULT false NOT NULL', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'is_profile_public' AND (COLUMN_DEFAULT IS NULL OR COLUMN_DEFAULT <> '0')), 'ALTER TABLE `user_profile` MODIFY COLUMN `is_profile_public` boolean NOT NULL DEFAULT false', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_applications' AND COLUMN_NAME = 'cover_letter_url'), 'ALTER TABLE `job_applications` ADD `cover_letter_url` varchar(500)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_details' AND COLUMN_NAME = 'zipcode' AND (DATA_TYPE <> 'varchar' OR CHARACTER_MAXIMUM_LENGTH <> 20)), 'ALTER TABLE `job_details` MODIFY COLUMN `zipcode` varchar(20)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_details' AND INDEX_NAME = 'active_idx'), 'DROP INDEX `active_idx` ON `job_details`', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'account' AND INDEX_NAME = 'idx_session_user_id') AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'account' AND INDEX_NAME = 'idx_account_user_id'), 'ALTER TABLE `account` RENAME INDEX `idx_session_user_id` TO `idx_account_user_id`', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'session' AND INDEX_NAME = 'idx_session_expires_at'), 'CREATE INDEX `idx_session_expires_at` ON `session` (`expires_at`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'work_experiences' AND COLUMN_NAME = 'job_title'), 'ALTER TABLE `work_experiences` ADD `job_title` varchar(100) DEFAULT '''' NOT NULL', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'work_experiences' AND COLUMN_NAME = 'description'), 'ALTER TABLE `work_experiences` ADD `description` text', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(EXISTS (SELECT 1 FROM information_schema.CHECK_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND CONSTRAINT_NAME = 'resigned_end_date_check') AND NOT EXISTS (SELECT 1 FROM information_schema.CHECK_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND CONSTRAINT_NAME = 'resigned_end_date_check' AND CHECK_CLAUSE LIKE '%`current` = true%'), 'ALTER TABLE `work_experiences` DROP CONSTRAINT `resigned_end_date_check`', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.CHECK_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND CONSTRAINT_NAME = 'resigned_end_date_check'), 'ALTER TABLE `work_experiences` ADD CONSTRAINT `resigned_end_date_check` CHECK ((`work_experiences`.`current` = true OR `work_experiences`.`end_date` IS NOT NULL))', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `organization_invitations` (
	`id` int AUTO_INCREMENT NOT NULL,
	`organization_id` int NOT NULL,
	`email` varchar(255) NOT NULL,
	`role` enum('owner','admin','recruiter','member') NOT NULL DEFAULT 'member',
	`token` varchar(255) NOT NULL,
	`invited_by` int NOT NULL,
	`status` enum('pending','accepted','expired','cancelled') NOT NULL DEFAULT 'pending',
	`expires_at` timestamp NOT NULL,
	`accepted_at` timestamp,
	`cancelled_at` timestamp,
	`cancelled_by` int,
	`expired_at` timestamp,
	`created_at` timestamp NOT NULL DEFAULT (now()),
	`updated_at` timestamp NOT NULL DEFAULT (now()) ON UPDATE CURRENT_TIMESTAMP,
	CONSTRAINT `organization_invitations_id` PRIMARY KEY(`id`),
	CONSTRAINT `organization_invitations_token_unique` UNIQUE(`token`)
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `job_alerts` (
	`id` int AUTO_INCREMENT NOT NULL,
	`user_id` int NOT NULL,
	`name` varchar(255) NOT NULL,
	`description` text NOT NULL,
	`state` varchar(255),
	`city` varchar(255),
	`search_query` text,
	`job_type` json,
	`skills` json,
	`experience_level` json,
	`is_active` boolean NOT NULL DEFAULT true,
	`is_paused` boolean NOT NULL DEFAULT false,
	`include_remote` boolean NOT NULL DEFAULT true,
	`frequency` enum('daily','weekly','monthly') NOT NULL DEFAULT 'weekly',
	`last_sent_at` timestamp,
	`created_at` timestamp NOT NULL DEFAULT (now()),
	`updated_at` timestamp NOT NULL DEFAULT (now()) ON UPDATE CURRENT_TIMESTAMP,
	CONSTRAINT `job_alerts_id` PRIMARY KEY(`id`),
	CONSTRAINT `job_alerts_check_search_query_or_filters` CHECK ((
            JSON_LENGTH(`job_alerts`.`job_type`) > 0 OR
            JSON_LENGTH(`job_alerts`.`skills`) > 0 OR
            JSON_LENGTH(`job_alerts`.`experience_level`) > 0 OR
            `job_alerts`.`city` IS NOT NULL OR
            `job_alerts`.`state` IS NOT NULL OR
            (`job_alerts`.`search_query` IS NOT NULL AND CHAR_LENGTH(TRIM(`job_alerts`.`search_query`)) > 0)
          ))
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `job_alert_matches` (
	`id` int AUTO_INCREMENT NOT NULL,
	`job_alert_id` int NOT NULL,
	`job_id` int NOT NULL,
	`match_score` float NOT NULL,
	`was_sent` boolean NOT NULL DEFAULT false,
	`matched_at` timestamp NOT NULL DEFAULT (now()),
	`created_at` timestamp NOT NULL DEFAULT (now()),
	CONSTRAINT `job_alert_matches_id` PRIMARY KEY(`id`)
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `email_preference_audit_log` (
	`id` int AUTO_INCREMENT NOT NULL,
	`user_id` int NOT NULL,
	`preference_type` varchar(100) NOT NULL,
	`context` enum('job_seeker','employer','global') NOT NULL,
	`previous_value` boolean,
	`new_value` boolean NOT NULL,
	`change_source` enum('account_settings','email_link') NOT NULL,
	`ip_address` varchar(45),
	`user_agent` text,
	`changed_at` timestamp NOT NULL DEFAULT (now()),
	CONSTRAINT `email_preference_audit_log_id` PRIMARY KEY(`id`)
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `user_skills` (
	`id` int AUTO_INCREMENT NOT NULL,
	`skill_id` int NOT NULL,
	`user_profile_id` int NOT NULL,
	`created_at` timestamp NOT NULL DEFAULT (now()),
	`updated_at` timestamp NOT NULL DEFAULT (now()) ON UPDATE CURRENT_TIMESTAMP,
	CONSTRAINT `user_skills_id` PRIMARY KEY(`id`),
	CONSTRAINT `user_skills_skill_id_user_profile_id_unique` UNIQUE(`skill_id`,`user_profile_id`)
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `job_preferences` (
	`id` int AUTO_INCREMENT NOT NULL,
	`user_profile_id` int NOT NULL,
	`job_types` json NOT NULL,
	`compensation_types` json NOT NULL,
	`volunteer_hours_per_week` enum('less_than_10_hours','10-20_hours','20-30_hours','30-40_hours','over_40_hours'),
	`work_schedule_days` json,
	`schedule_types` json,
	`work_arrangements` json,
	`commute_time` enum('up_to_15_minutes','up_to_30_minutes','up_to_45_minutes','up_to_60_minutes','up_to_90_minutes_or_more'),
	`willingness_to_relocate` enum('willing_anywhere','willing_domestically','willing_specific_regions','not_willing'),
	`created_at` timestamp NOT NULL DEFAULT (now()),
	`updated_at` timestamp NOT NULL DEFAULT (now()) ON UPDATE CURRENT_TIMESTAMP,
	CONSTRAINT `job_preferences_id` PRIMARY KEY(`id`),
	CONSTRAINT `job_preferences_user_profile_id_unique` UNIQUE(`user_profile_id`)
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `work_areas` (
	`id` int AUTO_INCREMENT NOT NULL,
	`name` varchar(255) NOT NULL,
	`created_at` timestamp NOT NULL DEFAULT (now()),
	CONSTRAINT `work_areas_id` PRIMARY KEY(`id`),
	CONSTRAINT `work_areas_name_unique` UNIQUE(`name`)
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `job_preference_work_areas` (
	`id` int AUTO_INCREMENT NOT NULL,
	`job_preference_id` int NOT NULL,
	`work_area_id` int NOT NULL,
	CONSTRAINT `job_preference_work_areas_id` PRIMARY KEY(`id`),
	CONSTRAINT `unq_preference_work_area` UNIQUE(`job_preference_id`,`work_area_id`)
);
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS `audit_logs` (
	`id` int AUTO_INCREMENT NOT NULL,
	`user_id` int,
	`user_email` varchar(255),
	`action` enum('auth.login','auth.logout','auth.register','auth.password_change','auth.password_reset','auth.email_verification','user.create','user.update','user.delete','user.deactivate','user.activate','user.profile_update','user.profile_visibility_change','organization.create','organization.update','organization.delete','organization.member_add','organization.member_remove','organization.member_role_change','job.create','job.update','job.delete','job.publish','job.unpublish','job.view','application.create','application.update','application.withdraw','application.status_change','application.view','saved_job.add','saved_job.remove','email_preferences.update','email_preferences.unsubscribe','email_preferences.resubscribe','file.upload','file.delete','file.view','admin.user_deactivate','admin.user_delete','admin.logs_view','system.error','system.warning') NOT NULL,
	`severity` enum('info','warning','error','critical') NOT NULL DEFAULT 'info',
	`resource_type` enum('user','user_profile','organization','organization_member','job','application','saved_job','email_preferences','file','session','account'),
	`resource_id` int,
	`resource_identifier` varchar(255),
	`ip_address` varchar(45),
	`user_agent` text,
	`session_id` varchar(255),
	`old_values` json,
	`new_values` json,
	`metadata` json,
	`description` text,
	`success` varchar(20) NOT NULL DEFAULT 'true',
	`error_message` text,
	`error_stack` text,
	`created_at` timestamp(3) NOT NULL DEFAULT (now()),
	CONSTRAINT `audit_logs_id` PRIMARY KEY(`id`)
);
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND CONSTRAINT_NAME = 'audit_logs_user_id_users_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `audit_logs` ADD CONSTRAINT `audit_logs_user_id_users_id_fk` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE set null ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'organization_invitations' AND CONSTRAINT_NAME = 'organization_invitations_organization_id_organizations_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `organization_invitations` ADD CONSTRAINT `organization_invitations_organization_id_organizations_id_fk` FOREIGN KEY (`organization_id`) REFERENCES `organizations`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'organization_invitations' AND CONSTRAINT_NAME = 'organization_invitations_invited_by_users_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `organization_invitations` ADD CONSTRAINT `organization_invitations_invited_by_users_id_fk` FOREIGN KEY (`invited_by`) REFERENCES `users`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'organization_invitations' AND CONSTRAINT_NAME = 'organization_invitations_cancelled_by_users_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `organization_invitations` ADD CONSTRAINT `organization_invitations_cancelled_by_users_id_fk` FOREIGN KEY (`cancelled_by`) REFERENCES `users`(`id`) ON DELETE set null ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alerts' AND CONSTRAINT_NAME = 'job_alerts_user_id_users_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `job_alerts` ADD CONSTRAINT `job_alerts_user_id_users_id_fk` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alert_matches' AND CONSTRAINT_NAME = 'job_alert_matches_job_alert_id_job_alerts_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `job_alert_matches` ADD CONSTRAINT `job_alert_matches_job_alert_id_job_alerts_id_fk` FOREIGN KEY (`job_alert_id`) REFERENCES `job_alerts`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alert_matches' AND CONSTRAINT_NAME = 'job_alert_matches_job_id_job_details_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `job_alert_matches` ADD CONSTRAINT `job_alert_matches_job_id_job_details_id_fk` FOREIGN KEY (`job_id`) REFERENCES `job_details`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'email_preference_audit_log' AND CONSTRAINT_NAME = 'email_preference_audit_log_user_id_users_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `email_preference_audit_log` ADD CONSTRAINT `email_preference_audit_log_user_id_users_id_fk` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'user_skills' AND CONSTRAINT_NAME = 'user_skills_skill_id_skills_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `user_skills` ADD CONSTRAINT `user_skills_skill_id_skills_id_fk` FOREIGN KEY (`skill_id`) REFERENCES `skills`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'user_skills' AND CONSTRAINT_NAME = 'user_skills_user_profile_id_user_profile_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `user_skills` ADD CONSTRAINT `user_skills_user_profile_id_user_profile_id_fk` FOREIGN KEY (`user_profile_id`) REFERENCES `user_profile`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'job_preferences' AND CONSTRAINT_NAME = 'job_preferences_user_profile_id_user_profile_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `job_preferences` ADD CONSTRAINT `job_preferences_user_profile_id_user_profile_id_fk` FOREIGN KEY (`user_profile_id`) REFERENCES `user_profile`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'job_preference_work_areas' AND CONSTRAINT_NAME = 'job_preference_work_areas_job_preference_ids_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `job_preference_work_areas` ADD CONSTRAINT `job_preference_work_areas_job_preference_ids_fk` FOREIGN KEY (`job_preference_id`) REFERENCES `job_preferences`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'job_preference_work_areas' AND CONSTRAINT_NAME = 'job_preference_work_areas_work_area_id_work_areas_id_fk' AND CONSTRAINT_TYPE = 'FOREIGN KEY'), 'ALTER TABLE `job_preference_work_areas` ADD CONSTRAINT `job_preference_work_areas_work_area_id_work_areas_id_fk` FOREIGN KEY (`work_area_id`) REFERENCES `work_areas`(`id`) ON DELETE cascade ON UPDATE no action', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_user_id'), 'CREATE INDEX `idx_audit_logs_user_id` ON `audit_logs` (`user_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_action'), 'CREATE INDEX `idx_audit_logs_action` ON `audit_logs` (`action`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_resource'), 'CREATE INDEX `idx_audit_logs_resource` ON `audit_logs` (`resource_type`,`resource_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_created_at'), 'CREATE INDEX `idx_audit_logs_created_at` ON `audit_logs` (`created_at`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_severity'), 'CREATE INDEX `idx_audit_logs_severity` ON `audit_logs` (`severity`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_session_id'), 'CREATE INDEX `idx_audit_logs_session_id` ON `audit_logs` (`session_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_ip_address'), 'CREATE INDEX `idx_audit_logs_ip_address` ON `audit_logs` (`ip_address`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_user_action'), 'CREATE INDEX `idx_audit_logs_user_action` ON `audit_logs` (`user_id`,`action`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_user_date'), 'CREATE INDEX `idx_audit_logs_user_date` ON `audit_logs` (`user_id`,`created_at`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'audit_logs' AND INDEX_NAME = 'idx_audit_logs_resource_date'), 'CREATE INDEX `idx_audit_logs_resource_date` ON `audit_logs` (`resource_type`,`resource_id`,`created_at`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organization_invitations' AND INDEX_NAME = 'idx_org_invitations_org'), 'CREATE INDEX `idx_org_invitations_org` ON `organization_invitations` (`organization_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organization_invitations' AND INDEX_NAME = 'idx_org_invitations_email'), 'CREATE INDEX `idx_org_invitations_email` ON `organization_invitations` (`email`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organization_invitations' AND INDEX_NAME = 'idx_org_invitations_token'), 'CREATE INDEX `idx_org_invitations_token` ON `organization_invitations` (`token`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organization_invitations' AND INDEX_NAME = 'idx_org_invitations_status'), 'CREATE INDEX `idx_org_invitations_status` ON `organization_invitations` (`status`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alerts' AND INDEX_NAME = 'job_alerts_user_id_idx'), 'CREATE INDEX `job_alerts_user_id_idx` ON `job_alerts` (`user_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alerts' AND INDEX_NAME = 'job_alerts_is_active_idx'), 'CREATE INDEX `job_alerts_is_active_idx` ON `job_alerts` (`is_active`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alerts' AND INDEX_NAME = 'job_alerts_is_paused_idx'), 'CREATE INDEX `job_alerts_is_paused_idx` ON `job_alerts` (`is_paused`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alerts' AND INDEX_NAME = 'job_alerts_frequency_idx'), 'CREATE INDEX `job_alerts_frequency_idx` ON `job_alerts` (`frequency`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alerts' AND INDEX_NAME = 'job_alerts_user_id_is_active_idx'), 'CREATE INDEX `job_alerts_user_id_is_active_idx` ON `job_alerts` (`user_id`,`is_active`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alert_matches' AND INDEX_NAME = 'job_alert_matches_job_alert_id_idx'), 'CREATE INDEX `job_alert_matches_job_alert_id_idx` ON `job_alert_matches` (`job_alert_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alert_matches' AND INDEX_NAME = 'job_alert_matches_job_id_idx'), 'CREATE INDEX `job_alert_matches_job_id_idx` ON `job_alert_matches` (`job_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alert_matches' AND INDEX_NAME = 'job_alert_matches_was_sent_idx'), 'CREATE INDEX `job_alert_matches_was_sent_idx` ON `job_alert_matches` (`was_sent`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_alert_matches' AND INDEX_NAME = 'job_alert_matches_job_alert_id_was_sent_idx'), 'CREATE INDEX `job_alert_matches_job_alert_id_was_sent_idx` ON `job_alert_matches` (`job_alert_id`,`was_sent`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'email_preference_audit_log' AND INDEX_NAME = 'idx_audit_user_id'), 'CREATE INDEX `idx_audit_user_id` ON `email_preference_audit_log` (`user_id`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'email_preference_audit_log' AND INDEX_NAME = 'idx_audit_preference_type'), 'CREATE INDEX `idx_audit_preference_type` ON `email_preference_audit_log` (`preference_type`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'email_preference_audit_log' AND INDEX_NAME = 'idx_audit_context'), 'CREATE INDEX `idx_audit_context` ON `email_preference_audit_log` (`context`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
SET @jp_bridge_sql = IF(NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'email_preference_audit_log' AND INDEX_NAME = 'idx_audit_changed_at'), 'CREATE INDEX `idx_audit_changed_at` ON `email_preference_audit_log` (`changed_at`)', 'DO 0');
--> statement-breakpoint
PREPARE jp_bridge_stmt FROM @jp_bridge_sql;
--> statement-breakpoint
EXECUTE jp_bridge_stmt;
--> statement-breakpoint
INSERT INTO `work_areas` (`name`)
SELECT v.`name` FROM (
SELECT 'Administration or office support' AS `name`
UNION ALL SELECT 'Communications/marketing/PR'
UNION ALL SELECT 'Community development or outreach'
UNION ALL SELECT 'Counseling or social services'
UNION ALL SELECT 'Education or teaching'
UNION ALL SELECT 'Finance or accounting services'
UNION ALL SELECT 'Food and beverage service'
UNION ALL SELECT 'Healthcare'
UNION ALL SELECT 'Information technology'
UNION ALL SELECT 'Legal'
UNION ALL SELECT 'Media/design/arts'
UNION ALL SELECT 'Ministry or pastoral care'
UNION ALL SELECT 'Music or worship arts'
UNION ALL SELECT 'Operations or facilities maintenance'
UNION ALL SELECT 'Science or research'
UNION ALL SELECT 'Supply chain or logistics'
UNION ALL SELECT 'Translation or linguistics'
UNION ALL SELECT 'Transportation or delivery'
UNION ALL SELECT 'Travel/events/hospitality'
UNION ALL SELECT 'Youth or children programs'
) AS v
WHERE NOT EXISTS (SELECT 1 FROM `work_areas` w WHERE w.`name` = v.`name`);
--> statement-breakpoint
DEALLOCATE PREPARE jp_bridge_stmt;
