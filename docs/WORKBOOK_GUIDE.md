# Workbook and operator guide

Use the samples as examples, not a fixed required template. Recognized headers can start at different rows/columns and use case, spacing and punctuation variants. Two-row split headings and actual merged ranges are understood. Repeated headers start new tables. Grouped set data must repeat its set name or use an actual merge; blank cells are not guessed from the row above. Unsupported/unmapped business columns with values require review.

## Question tables

Supply Question Name (technical name), Question Text, Question Type, Question Category (Custom or Standard), and Scope when the worksheet does not establish Screening or Job Specific scope. Standard questions are looked up where needed and excluded from custom creation. Screening questions require explicit Diversity Yes/No unless a verified workbook-specific blank policy is selected. Job-Specific Diversity true is rejected; false/blank has no Diversity control.

| Intended type | Example accepted text | Options |
| --- | --- | --- |
| Information | Information statement, Info Text, Information Text | No answers |
| Text small / large | Free Text (Small), Small Text, Large Text | Explicit variant or Free Text plus Input Size |
| Yes/No | Yes/No, Radio Button (Yes/No) | Fixed Yes, No in that order |
| Single select | Single Select, Single-Select, Dropdown Single Select, Single Selection | At least two ordered answers |
| Multiple select | Multi Select, Multiple Select, Dropdown Multi-Select | At least two ordered answers |
| Checkbox | Checkbox, Check Box | Fixed Confirmed |
| Currency | Currency (INR), INR, Indian Rupee, ₹ | Current tenant dictionary validates code; conflicting explicit sources require review |

Answer options can be inline Values, a JSON string array, quote-aware delimited content, or rows in a separate table with Question Name, Answer Value and optional Scope/Answer Order. Use Scope when a name exists in both libraries. Inline and separate options must agree in value/order. Mixed unquoted semicolon/pipe separators and unquoted comma-separated lists require an explicit Answer Delimiter (comma, semicolon, pipe or newline). In automatic multiline mode, each physical line is one option; choose an explicit delimiter when another segmentation is intended. Quoted answers preserve punctuation and embedded newlines. Do not use delimiter syntax for info/text/currency fields. Arbitrary radio/checkbox values cannot be written.

A combined Diversity Scope cell can contain `No | library` or `No | job_specific`. Its scope and Boolean must agree with any separate columns/worksheet context. Blank Diversity policies are opt-in and apply only to Diversity; they do not turn arbitrary blank flags into No. Black-filled blank resolution supports direct/indexed/theme fills and tints, while uncertain conditional fill requires explicit values.

## Question Set tables

Supply Set Name/Screening Question Set Name and Question Name/Screening Question Name per assignment. Set-level Job Ad Type (Public/Internal), Org Field: <exact label>, Active and Allow Pictures can repeat or inherit from an actual merge. Any conflicting repeated set value is reviewed. Both merged set-level columns and repeated-row layouts are included in the samples.

Question Set order follows workbook assignment order. Existing omitted assignments follow in their old relative order. Required/Mandatory accepts Yes/No, True/False, Required/Mandatory/Optional. Visibility accepts All Users or Users with full access (and supported Boolean equivalents). Blank existing flags are preserved; new missing flags are false. New sets default inactive and pictures false; creation requires job-ad type and every active organization criterion. Explicit All is allowed, but blank does not mean All.

Branching needs Branching Question=Yes, exact Parent Question Name, exact Trigger Answer and exact Child Question Name. Both questions must be assigned. Supported one-level graphs resolve actual saved question/answer identities. Prose ParentChild Logic is accepted only when it exactly agrees with the explicit trigger → child mapping; other prose is reviewed.

Knock Out=Yes requires an exact Trigger Answer and approved Rejection Reason ID. If email is requested, use explicit approved Rejection Email Subject and Rejection Email Content with ONE_HOUR Rejection Delay. Template/reason display labels, other delays and rule-removal requests are reviewed because their permitted identity/mutation contracts are missing. Do not substitute guessed IDs.

## Read review results

The plan/report retains source worksheet, row/cell, original value, normalized value and field dispositions. Fix the stated cause and start a fresh reviewed batch. Unsupported fields are never silently dropped. Question assignment metadata must match the resolved library text/type/Diversity/options. A supplied Record ID currently requires review; updates use an exact scoped technical name plus independently verified record identity.

Analyze creates a plan without writes. Create skips identical records and refuses differing existing records. Update creates missing records and performs supported identity-preserving changes. A batch with valid and invalid independent records can execute the valid records after review; dependent sets remain blocked until referenced questions are fully verified.

TEXT_VERIFIED is partial, not full success: the persisted size was absent from available readback. CREATED_INACTIVE requires conflict review before a new activation batch. WRITE_UNCONFIRMED requires reconciliation of the same run; never retry by creating another batch blindly. The dashboard's detailed messages and record identity provide the review starting point.
