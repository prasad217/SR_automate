# Implemented capabilities and boundaries

Every enabled operation has executable dispatch code. Offline tests run it against a persistent HTTP tenant; this does not prove the vendor contract is unchanged. No native PAD, Windows PowerShell 5.1 or live-tenant validation was possible in this environment.

| Engine | Implemented behavior | Evidence and limitations |
| --- | --- | --- |
| Screening | All eight variants; create; guarded normal-editor update; duplicate protection; independent detail readback | Historical request/editor evidence; all variants pass synthetic lifecycle and DOM fixtures. Existing answer removal is gated. |
| Job-Specific | All eight variants; scoped creation; guarded ID-associated native updates; independent scope/identity readback | Recovered historical engine selectors; all variants pass synthetic lifecycle; recovered text/multi-select controls pass DOM fixtures. Native current-tenant controls remain unvalidated. Diversity true is rejected. |
| Question Set | Independent existing-library lookup; both supplied layout patterns; creation; assignment-preserving update; order, Required, visibility, pictures, job-ad type, organization criteria; supported branch/knockout; separate inactive readback and approved activation | Captured request/response shapes, 422 persistence, full PUT and activation evidence. Fresh overlap and metadata checks; complete inactive configuration must match before reporting recovered success. |

Questions use information statement, small/large text, fixed Yes/No, single/multiple select, fixed Confirmed checkbox and currency. Arbitrary radio/checkbox answers, info/text answers, irrelevant size/selection/currency fields and conflicting currency sources require review. Currency codes are checked against the current tenant dictionary. Currency (INR), INR, Indian Rupee and ₹ resolve deterministically. Business text remains unchanged.

Question Sets preserve omitted assignments in their previous relative order after workbook-listed questions. Missing existing flags retain their values; new omitted Required and visibility flags are false. New sets default inactive and pictures false. Existing active sets stay active during approved updates rather than being deactivated as a side effect. Organization values are matched against exact discovered labels; missing criteria do not mean unrestricted access.

Supported branch rules use explicit Parent Question Name, Trigger Answer and Child Question Name; the one-level graph, supported non-Diversity single-select dropdown parent and exact saved answer/canonical identities must validate. Knockout rules require explicit trigger, exact authorized Rejection Reason ID and, when email is requested, explicit subject/content plus the captured ONE_HOUR delay. Unrelated existing rules survive; conflicting replacement is gated.

## Precise remaining gates

| Capability | Result today | Evidence needed to enable it |
| --- | --- | --- |
| Rejection Reason display labels | Review; exact approved Reason ID is accepted | Permitted current UI identity lookup or documented identity-discovery response and normal selection controls |
| Email template display names | Review; explicit approved subject/content supported | Current authorized template identity/content lookup and selection/readback contract |
| Other email delays, including 48 hours | Review | Exact currently supported enum or normal UI selection plus independent persisted readback |
| Replace/remove existing branch/knockout rules | Review; unrelated rules preserved | Permitted before/after normal UI or API captures establishing replacement/removal semantics and identity preservation |
| Internal organization continuation | Stop if nextChunkId is present | Exact authorized next-page request parameter/behavior; no cursor parameter is guessed |
| Answer option removal / renaming technical identity | Review or no supported rename mapping | Scope-specific normal controls and independent identity/dependency readback for those mutations |
| Explicit workbook Record ID | Question Set assignments validate supplied ID against the resolved question; creation rows remain review | Renaming/ID-directed mutation still requires a verified contract |
| Persisted text size absent from detail response | TEXT_VERIFIED, partial success only | Independent persisted size exposure or separate normal read-only editor inspection; never count as fully verified |
| Unknown conditional fill | Blank Diversity requires explicit Yes/No | Effective conditional-format evaluation; current reader conservatively treats any worksheet conditional formatting as unknown |
| Arbitrary client layouts / original workbooks | Explainable review where headers cannot resolve | A sanitized original example to extend deterministic mappings; screenshot-derived formats are reconstructed fixtures |

AUTO/TARGETED exact-name DOM search requires an explicit complete first page or explicit empty state and stable results. Multi-page target results stop. Use FULL when search cannot establish complete exact identity; neither search similarity nor guessed aliases can identify an existing question. Full Job-Specific paging validates scope, page, stable total and unique IDs. Test-only benchmark UI is simulated and excludes real browser/PAD latency.

See SAP_ACADEMY_FUNCTIONAL_RULES.md for v1.1.1 duplicate, overlap, 100/500 limits, single-select branching, skip-and-continue and separate report contracts. Missing metadata is never converted into verified false defaults.
