-- Member-level usage attribution start timestamp (`usage_since`, epoch ms).
-- Existing members remain NULL (= no cutoff, preserving all historical buckets).
-- Newly created members default to `created_at` so pre-join local history does not pollute family quota.
ALTER TABLE members ADD COLUMN usage_since INTEGER;
