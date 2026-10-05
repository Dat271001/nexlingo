# Quiet Roadmap Waiting

Approved by the user's request: remove Back and Check again buttons while
creating the roadmap; keep shimmer and fetch status in the background.

| State | Presentation and behavior |
| --- | --- |
| ROADMAP_GENERATING | Existing title/shimmer; no AppBar Back or footer buttons |
| Long wait | Keep shimmer and existing long-wait copy; automatic status reads continue |
| Transient read failure | Preserve shimmer; retry GET after at least 10 seconds, respecting longer backend retry delays |
| ROADMAP_FAILED | Preserve explicit retry and Back; never automatically repeat the generation POST |
| Next backend step | Existing SessionBloc/resolver transitions without client-inferred completion |

Preserve single-flight reads, lifecycle/visibility pause, logout and system Back.
System Back still reviews saved results without reopening the test. No backend,
auth, persistence or completion-rule changes. Reuse SetupStage and existing
shimmer/tokens. Verification: formatter and scoped diff check; no device/build
or rendered verification in this quick pass.
