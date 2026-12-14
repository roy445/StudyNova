-- StudyNova mock SQL 0212: 111-E1 part 4/4. Run in number order 0209-0231 in Neon. Re-run safe.
-- Verification (read-only): expect 1 hub (published), 1 bank, 53 memberships.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$279dcf00-e895-51e1-aa30-f05c54196cf7$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:279dcf00-e895-51e1-aa30-f05c54196cf7$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid) AS memberships;

-- Publish (Wei approved publishing complete mocks; upload images to public/ first):
UPDATE exam_hubs SET status = 'published' WHERE id = $r$279dcf00-e895-51e1-aa30-f05c54196cf7$r$::uuid;


