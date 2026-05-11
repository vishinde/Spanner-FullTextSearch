/*
1. Universal Coordinate & Description Search (FTS with Highlighting)
Uses named parameters to wrap search hits inside custom tags while extracting context fragments directly from the storage layer.
*/
SELECT GroupId, ArtifactId, Version,
       SNIPPET(
         Description, 
         'example AND 74', 
         options => 'open_tags=<b>,close_tags=</b>'
       ) AS Matching_Context,
       SCORE(Coordinates_Tokens) AS Text_Relevance
FROM Components
WHERE SEARCH(Coordinates_Tokens, 'example AND 74') 
   OR SEARCH(Desc_Tokens, 'example AND 74')
ORDER BY Text_Relevance DESC;

/*
2. Autocomplete Typeahead (Substring Sub-millisecond matching)
Simulates active character evaluation inside an IDE package installation stream or artifact registry manager search box.
*/
SELECT ArtifactId, Version
FROM Components
WHERE SEARCH_SUBSTRING(Name_Substrings, 'log4');

/*
3. Typo-Tolerant Approximate Matching (Fuzzy N-Grams Engine)
Uses n-gram trigram intersections to find package names despite human typos, returning a mathematical similarity scale.
*/
-- Evaluates the trigram overlap for misspellings like missing an 'e' in authenticator
SELECT ArtifactId, Version,
       SCORE_NGRAMS(Name_Substrings, 'authnticator') AS Similarity_Score
FROM Components
WHERE SEARCH_NGRAMS(Name_Substrings, 'authnticator')
ORDER BY Similarity_Score DESC;

/*
4. Exact File Signature Verification (Relational Seek Strategy)
Bypasses the full-text compute cluster pipelines entirely to handle deterministic verification files inside a standard relational tree.
*/
SELECT c.GroupId, c.ArtifactId, c.Version, a.FileName, a.FileSize
FROM Components c
JOIN Assets a ON c.ComponentId = a.ComponentId
WHERE a.Sha256Hash = FROM_HEX('e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');

/*
5. Deep Structural Document Search (Transactional JSON Contentment)
Evaluates dynamic paths across schemaless ecosystem attributes. Spanner flattens the execution plan to scan inverted nodes natively without performance degradation.
*/
-- Explicitly coerces the string target payload to a proper JSON type descriptor
SELECT ComponentId, JSON_VALUE(RawManifest, '$.name') AS PackageName
FROM Components
WHERE Format = 'npm'
  AND JSON_CONTAINS(RawManifest, JSON '{"dependencies": {"log4j": "2.17.1"}}');

-- Multi-attribute structural traversal inside a single operator pass
SELECT ComponentId
FROM Components
WHERE JSON_CONTAINS(RawManifest, JSON '{"name": "log4j-core", "author": "DevOps Ingestion Pipeline"}');

/*
6. Value Casting & Path Scans
Extracts deeply nested primitives, maps string vectors via comparison predicates, and enforces explicit typing arrays for data isolation.
*/
SELECT ComponentId
FROM Components
WHERE Format = 'docker'
  AND JSON_VALUE(RawManifest, '$.config.Env') LIKE '%JAVA_VERSION=17%';

SELECT ComponentId, CAST(JSON_VALUE(RawManifest, '$.build_id') AS INT64) AS BuildNumber
FROM Components
WHERE CAST(JSON_VALUE(RawManifest, '$.build_id') AS INT64) > 9005;

/*
7. Core Index Diagnostic Introspection (Inverted Inversion Inspection)
Decouples binary structural tokens into a clean, human-readable string collection to verify exactly how Spanner parsers break apart raw data packages.
*/
SELECT ComponentId, Format,
       DEBUG_TOKENLIST(Manifest_Tokens) AS Raw_Extracted_Index_Tokens
FROM Components
WHERE ComponentId = 'your-target-package-id-here';
