-- ============================================================================
-- DDL Script: Comprehensive Spanner Schema for Nexus Repository Use Case
-- Includes: Full-Text, Substring, Fuzzy N-Grams, Interleaved Tables, and JSON
-- ============================================================================

-- 1. PARENT TABLE: Components (Logical Packages)
CREATE TABLE Components (
  ComponentId STRING(36) NOT NULL,
  GroupId STRING(MAX) NOT NULL,
  ArtifactId STRING(MAX) NOT NULL,
  Version STRING(MAX) NOT NULL,
  Description STRING(MAX),
  Format STRING(32) NOT NULL, -- 'npm', 'docker', 'maven'
  RawManifest JSON NOT NULL,
  
  -- Full-Text Tokenlist: Coordinates & Metadata
  Coordinates_Tokens TOKENLIST AS (
    TOKENLIST_CONCAT(
      TOKENIZE_FULLTEXT(GroupId),
      TOKENIZE_FULLTEXT(ArtifactId)
    )
  ) HIDDEN,
  
  Desc_Tokens TOKENLIST AS (TOKENIZE_FULLTEXT(Description)) HIDDEN,
  
  -- Substring & N-Gram Tokenlist: Handles precise substrings and fuzzy typo tolerances
  Name_Substrings TOKENLIST AS (TOKENIZE_SUBSTRING(ArtifactId, ngram_size_min => 3, ngram_size_max => 4)) HIDDEN,
  
  -- JSON Tokenlist: Deeply indexes paths, keys, and values up to 80 levels deep
  Manifest_Tokens TOKENLIST AS (TOKENIZE_JSON(RawManifest)) HIDDEN
) PRIMARY KEY (ComponentId);

-- ============================================================================
-- SEARCH INDICES
-- ============================================================================

-- Index for Universal Keyword, Description Search, and Substring Typeahead
CREATE SEARCH INDEX ComponentSearchIdx 
ON Components (Coordinates_Tokens, Desc_Tokens, Name_Substrings)
STORING (GroupId, ArtifactId, Version, Description); -- Added Description to allow index-only Snippet parsing

-- Index for Deep JSON Manifest Search (Partitioned by package ecosystem format)
CREATE SEARCH INDEX JSONManifestIdx 
ON Components (Manifest_Tokens)
PARTITION BY (Format);

-- 2. CHILD TABLE: Assets (Physical Files - Interleaved for physical co-location)
CREATE TABLE Assets (
  ComponentId STRING(36) NOT NULL,
  AssetId STRING(36) NOT NULL,
  FileName STRING(MAX) NOT NULL,
  Sha256Hash BYTES(32) NOT NULL, -- Optimized: 32-byte raw binary hash instead of 64-character string
  FileSize INT64
) PRIMARY KEY (ComponentId, AssetId),
  INTERLEAVE IN PARENT Components ON DELETE CASCADE;

-- ============================================================================
-- SECONDARY INDICES
-- ============================================================================

-- Standard Relational Secondary Index for sub-millisecond File Hash lookups
CREATE INDEX AssetsByHash 
ON Assets (Sha256Hash) 
STORING (FileName, FileSize);