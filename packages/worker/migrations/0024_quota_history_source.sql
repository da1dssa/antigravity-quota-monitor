-- Track masked contributor source label on each quota_history point for tooltip attribution.
ALTER TABLE quota_history ADD COLUMN source_label TEXT;
