# Protocol coverage audit

Source: offline re-inspection of the supplied second capture (677 records, 11 SSE streams). Only aggregate event and operation counts are recorded here; no private conversation content, raw HTTP headers, credentials, captured URLs, or captured scripts are committed.

Observed named events: message (3960), update_session (20), ready (11), update_chat_status (9), close (9), title (4), update_file (3).

Observed explicit patch operations, including batch children: APPEND (31), SET (24), BATCH (20). The top-level omitted operation inherits the preceding top-level operation in the observed sequences. Batch child operations default to SET in the implemented subset. Fragment array SET replaces the complete fragment array rather than appending duplicate IDs. The reducer now retains tool references, quasi status, usage breakdown, model type, session timestamps, file status, close behavior, and chat status. Malformed JSON is counted rather than terminating the parser.

Two of 11 streams lack an observed close event. Never treat transport EOF as confirmed successful completion merely because text was received.

This update adds synthetic regression test source. It is not evidence of actual account authentication, successful network generation, full protocol conformance, or a passing HarmonyOS build. No network-dependent UI actions were enabled.
