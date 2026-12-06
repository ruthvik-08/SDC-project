-- ============================================================================
-- KRISHIJAL MYSQL 8.0 RELATIONAL DATABASE SCHEMA (database/crop_stress_db.sql)
-- ============================================================================
-- Purpose:
--   Defines the 6 normalized tables used by backend/main.py to store farmer
--   records, district baselines, crop metadata, soil readings, ML prediction
--   results, and an audit log of Irrigation Officer checks.
--
-- Relationships Overview:
--   - districts (1) -> soil_info (N) & irrigation_predictions (N)
--   - crops (1)     -> irrigation_predictions (N)
--   - farmers (1)   -> irrigation_predictions (N) & prediction_history (N)
--   - soil_info (1) -> irrigation_predictions (N)
--   - irrigation_predictions (1) -> prediction_history (N)
--   All foreign keys use ON DELETE CASCADE so deleting a parent record
--   automatically cleans up dependent child rows without leaving orphans.
-- ============================================================================

-- Create the database if it does not already exist and switch to it.
CREATE DATABASE IF NOT EXISTS crop_stress_db;
USE crop_stress_db;

-- ----------------------------------------------------------------------------
-- TABLE 1: farmers
-- Stores registered farmer profiles managed from the Farmer Records screen
-- (#/farmers via GET/POST/PUT/DELETE /api/farmers) and linked during POST /predict.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS farmers (
    farmer_id INT AUTO_INCREMENT PRIMARY KEY, -- Unique ID automatically generated for each farmer
    farmer_name VARCHAR(120) NOT NULL,        -- Required farmer full name
    phone VARCHAR(30) DEFAULT '',             -- Optional contact number
    village VARCHAR(120) DEFAULT '',          -- Optional village / mandal name
    state_name VARCHAR(100) NOT NULL,         -- State or Union Territory name
    district_name VARCHAR(100) NOT NULL,      -- District name
    primary_crop VARCHAR(80) DEFAULT 'Cotton',-- Main crop grown by the farmer
    soil_type VARCHAR(80) DEFAULT 'Loamy',    -- Dominant soil type on the farm
    land_area_acres DECIMAL(6,2) DEFAULT 2.50,-- Farm size in acres
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Time record was created
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP -- Auto-updates on PUT edit
);

-- ----------------------------------------------------------------------------
-- TABLE 2: districts
-- Stores unique Indian (State, District) reference pairs and baseline weather
-- means so repeated predictions reuse the same district_id without duplication.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS districts (
    district_id INT AUTO_INCREMENT PRIMARY KEY, -- Primary key referenced by soil_info & predictions
    state_name VARCHAR(100) NOT NULL,           -- State or UT name
    district_name VARCHAR(100) NOT NULL,        -- District name
    lgd_code INT NULL,                          -- Official Local Government Directory (LGD) code
    avg_temperature DECIMAL(5,2) DEFAULT 28.00, -- Baseline mean temperature (°C)
    avg_rainfall DECIMAL(6,2) DEFAULT 0.00,     -- Baseline rainfall (mm)
    avg_humidity DECIMAL(5,2) DEFAULT 60.00,    -- Baseline relative humidity (%)
    UNIQUE KEY unique_state_district (state_name, district_name) -- Prevents duplicate district entries
);

-- ----------------------------------------------------------------------------
-- TABLE 3: crops
-- Lookup table holding unique (crop_name, growth_stage) combinations such as
-- ('Cotton', 'Reproductive') referenced by irrigation_predictions.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS crops (
    crop_id INT AUTO_INCREMENT PRIMARY KEY,     -- Primary key referenced by irrigation_predictions
    crop_name VARCHAR(80) NOT NULL,             -- Crop type (Cotton, Rice, Wheat, etc.)
    growth_stage VARCHAR(80) NOT NULL,          -- Growth phase (Initial, Vegetative, Reproductive, Maturity)
    UNIQUE KEY unique_crop_stage (crop_name, growth_stage) -- Ensures each crop+stage pair is stored once
);

-- ----------------------------------------------------------------------------
-- TABLE 4: soil_info
-- Stores each prediction's soil moisture, soil pH, and organic carbon snapshot
-- linked to its parent district record via district_id.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS soil_info (
    soil_id INT AUTO_INCREMENT PRIMARY KEY,     -- Unique ID for each soil measurement snapshot
    district_id INT NOT NULL,                   -- Links soil snapshot back to the districts table
    soil_type VARCHAR(80) DEFAULT 'Loamy',      -- Soil category (Loamy, Black Clay, Red Loam, etc.)
    soil_moisture DECIMAL(5,3) NOT NULL,        -- Effective root-zone soil wetness (0.000 to 1.000)
    soil_ph DECIMAL(4,2) DEFAULT 7.40,          -- Soil pH acidity/alkalinity value
    soil_organic_carbon DECIMAL(5,2) DEFAULT 0.48, -- Soil organic carbon (%)
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Timestamp of soil log
    FOREIGN KEY (district_id) REFERENCES districts(district_id) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- TABLE 5: irrigation_predictions
-- Core fact table connecting farmer, district, crop, and soil_info snapshots
-- with the weather inputs and ML outputs (stress class, priority score, depth).
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS irrigation_predictions (
    prediction_id INT AUTO_INCREMENT PRIMARY KEY, -- Unique prediction assessment ID
    farmer_id INT NULL,                           -- Optional FK to farmers (NULL for anonymous district checks)
    district_id INT NOT NULL,                     -- Required FK to districts table
    crop_id INT NOT NULL,                         -- Required FK to crops table
    soil_id INT NOT NULL,                         -- Required FK to soil_info snapshot
    temperature DECIMAL(5,2) NOT NULL,            -- Input temperature (°C)
    humidity DECIMAL(5,2) NOT NULL,               -- Input humidity (%)
    rainfall DECIMAL(6,2) NOT NULL,               -- Input rainfall (mm)
    soil_moisture DECIMAL(5,3) NOT NULL,          -- Input effective soil wetness
    soil_ph DECIMAL(4,2) DEFAULT 7.40,            -- Input soil pH
    soil_organic_carbon DECIMAL(5,2) DEFAULT 0.48,-- Input soil organic carbon (%)
    stress_level VARCHAR(50) NOT NULL,            -- Predicted class label: Low, Moderate, High, or Severe
    stress_code INT NOT NULL,                     -- Numeric class code: 0, 1, 2, or 3
    priority_index DECIMAL(5,2) NOT NULL,         -- Predicted Irrigation Priority Index (0.00 to 100.00)
    priority_category VARCHAR(60) NOT NULL,       -- Category: Low, Medium, High, or Critical Priority
    recommended_depth VARCHAR(50) NOT NULL,       -- Recommended irrigation release depth (e.g., 35-45 mm)
    daily_deficit DECIMAL(6,2) DEFAULT 0.00,      -- Calculated daily water deficit (mm/day)
    advisory TEXT,                                -- Plain-English irrigation recommendation for officers
    predicted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Timestamp when POST /predict ran
    FOREIGN KEY (farmer_id) REFERENCES farmers(farmer_id) ON DELETE CASCADE,
    FOREIGN KEY (district_id) REFERENCES districts(district_id) ON DELETE CASCADE,
    FOREIGN KEY (crop_id) REFERENCES crops(crop_id) ON DELETE CASCADE,
    FOREIGN KEY (soil_id) REFERENCES soil_info(soil_id) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- TABLE 6: prediction_history
-- Audit trail storing human-readable activity notes for each saved prediction.
-- Joined with irrigation_predictions in GET /api/predictions/history.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS prediction_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,    -- Unique history entry ID
    prediction_id INT NOT NULL,                   -- Links directly to the parent irrigation_predictions row
    farmer_id INT NULL,                           -- Optional link to the farmer associated with this log
    action_note VARCHAR(255) NOT NULL,            -- Summary text generated by POST /predict
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Time audit entry was logged
    FOREIGN KEY (prediction_id) REFERENCES irrigation_predictions(prediction_id) ON DELETE CASCADE,
    FOREIGN KEY (farmer_id) REFERENCES farmers(farmer_id) ON DELETE CASCADE
);
