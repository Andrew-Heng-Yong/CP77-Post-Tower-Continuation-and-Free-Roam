# Static vanilla-parity auditing

The [24 November installed entry audit](../../prealpha/quest_entry_audit_20261124_01/REPORT.md) reconciles the current R6.3 selection to 80 gigs and 80 side jobs, with a [title-by-title index](../../prealpha/quest_entry_audit_20261124_01/ENTRIES.md). It covers how entries become visible and records the Voodoo Treasure and Bartmoss findings. Qualification of complete quest lifecycles, rewards and arbitrary in-progress saves remains open.

## A1 — Existing verified building blocks

**Status:** component mechanisms are recorded; a comprehensive current quest-restoration auditor is **not built** by this documentation task.

**Prerequisites:** a future explicitly scoped audit task, current-state baseline, correct policy/whitelist, matching raw vanilla sources and current private resources. Outputs belong in a fresh task-specific directory. Avoid building or deploying as a side effect of an audit.

| Existing source | What is reusable | Limit |
| --- | --- | --- |
| `prealpha/phone_support_ph1/model.py` | Handle-aware quest-phase normalization, nested graph edges | Not a general scene/world parser |
| `diagnostics/phone_restoration_preparation_20261029_01/analyze_01.py` | Scene/phase phone request/reader/ack analysis | Pinned bounded inventory and output paths |
| `tools/audit_activity_batches_b1.py` | Nested graph flattening/lifecycle analysis | Old scope and imports; inspect before reuse |
| `prealpha/phone_support_ph1/semantic_01.py` | Retained-node/edge/native cleanup comparisons | Exact PH1 resource contracts, not all quests |
| `prealpha/phone_studios_ph3/semantic_01.py` | Root versus nested prefab coverage; generated IDs | Bounded XL parser; opaque sector limitation |
| `prealpha/world_support_wa3/private_sectors/verification_comprehensive_01.json` | Independent retained opaque-byte/placement verification result | Exact WA3 cohort, not arbitrary sectors |
| `prealpha/consolidation_repair_cr1/candidate_01/selected_resources_01.json` | Corrective-donor regression catalogue | Historical hashes must be matched to current successors |

**Commands:** read these sources and their result manifests; adapt approved mechanisms into a fresh auditor rather than running their pinned scripts wholesale. No current comprehensive-auditor command exists. The next-session [handoff](../maintenance/instruction-system-20261029/HANDOFF.md) defines that future task; do not mistake the plan for an executed audit.

## A2 — Required audit method

**Status:** acceptance design for the future auditor, not a current parity result.

1. Pin current installed package/source and native provider precedence. Separate real vanilla, modified official depots, private copies and raw historical caches.
2. Reconcile the audit denominator: selected/excluded/conditional/held quests, exact native IDs, gig/side/minor/repeatable families. Entry catalogue totals are not stage coverage.
3. Build recursive phase and scene dependency closure. Resolve handles, actual entry sockets, nested graph edges, cut/termination paths and unreachable branches. Missing data stays UNKNOWN rather than disappearing from totals.
4. Map entry/admission, native progress and parent ownership; actor/community/prefab/variant/workspot/camera/marker dependencies; phone/message request-handler-ack chains; cleanup and shared leases; outcomes, rewards/counters/vehicles; saved identities and reload obligations.
5. Compare normalized vanilla/private graphs with an explicit allowlist of intentional differences: Tower handoff, R4 voice/presentation, eligibility/history safeguards and documented bounded adaptations. Do not count those as silent parity successes or mechanically “repair” them back to vanilla.
6. Test negative controls from actual past failures: discarded CR1 donor; lost nested edges; wrong relative/full NodeRef; missing root studio prefab; missing initializer/cleanup; deadlock on a call's own interruption flag; generated-ID collision with no depot collision; unreachable Meredith branch; ambiguous original owner; repeated reward; opaque sector.
7. Emit classifications with evidence: PASS within named scope, intentional deviation, confirmed gap, conditional, blocked/opaque, unknown or live-only. Include resource/hash/graph/node/socket references, rationale and confidence. Static PASS must not certify gameplay or an arbitrary saved-owner state.

**Expected outputs:** machine-readable provider/resource manifest, normalized graph/dependency index, source-to-private mapping, intentional-difference registry, per-quest/per-stage findings, unresolved data list, regression results and a concise report. Include hashes, tool versions and deterministic inputs so another run can reproduce the conclusions.

**Verification:** fail closed on missing/decode-unsupported resources, dangling handles, unexamined optional branches and unsupported YAML; check completeness of traversal and denominator independently. Keep source-only defects separate from user-observed failures. No game/save/fact writes, installations or package changes belong to static auditing unless a later task expressly changes scope.

## A3 — Runtime follow-up boundary

**Prerequisites:** a separate authorized gameplay/repair task and appropriate disposable fixture. **Expected evidence:** exact route, outcomes, interruptions, save/reload and reward uniqueness, not just “quest appears.” **Verification:** preserve master saves and compare actual ownership/history. Static auditors should list these follow-ups rather than ask the user to replay every quest or mutate facts to manufacture a PASS.
