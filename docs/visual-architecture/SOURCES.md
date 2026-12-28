# CampusFlow · implementation map

The calculator reads course data into editable rows. Changing a scenario does not rewrite course grades.

Based on `22ee25ae3b5b018bb366b181f6159dc865532b4f`. These diagrams summarize selected source paths. They do not certify a deployed environment.

| Diagram | PNG | Editable SVG |
| --- | --- | --- |
| Workflow Light | [Open](workflow-light.png) | [Edit](workflow-light.svg) |
| Workflow Dark | [Open](workflow-dark.png) | [Edit](workflow-dark.svg) |
| Architecture | [Open](architecture.png) | [Edit](architecture.svg) |
| Linkedin | [Open](linkedin.png) | [Edit](linkedin.svg) |

[Shared diagram data](diagram.json) defines the labels, order, branches and source keys for both themes. The SVGs retain text. The PNGs preserve the intended typography.

## Reading the arrows

The rows below pair each transition with its implementation references. Numbers refer to the source table. Dashed connectors show conditional paths or related outcomes.

| View | From | To | Condition or operation | Sources |
| --- | --- | --- | --- | --- |
| Workflow | Courses | GPA editor | Read grade and hours | 1, 2 |
| Workflow | GPA editor | Weight grades | Points times credits | 2, 3 |
| Workflow | Weight grades | GPA banner | Divide by credits | 2, 3 |
| Branch | Courses | Local courses | Read or edit · User-scoped keys | 1, 2 |
| Branch | GPA editor | Skip row | Missing grade · Require positive hours | 2 |
| Branch | Weight grades | Skip entry | Unknown grade · No grade points | 2, 3 |
| Branch | GPA banner | Return zero | Zero credits · No division | 2, 3 |
| Course storage | Flutter screens | Riverpod | Update course state | 1, 2 |
| Course storage | Riverpod | SharedPreferences | User-scoped JSON | 1, 2 |
| Library search | Search field | Library provider | Track request order | 4 |
| Library search | Library provider | Open Library | Fetch results via Dio | 4 |
| Overview | Load your courses | Try a different grade | Adjust a row in the calculator. | 1, 2, 3 |
| Overview | Try a different grade | See the weighted result | Only graded credits count toward GPA. | 1, 2, 3 |

## Source references

| Key | Responsibility | Files at the reviewed revision |
| --- | --- | --- |
| 1 | Local state | [lib/routing/app_router.dart L53–75](../../lib/routing/app_router.dart#L53-L75) · [lib/providers/courses_provider.dart L18–38](../../lib/providers/courses_provider.dart#L18-L38) · [lib/services/storage_service.dart L16–34](../../lib/services/storage_service.dart#L16-L34) |
| 2 | Calculator | [lib/screens/tools/gpa_calculator_screen.dart L47–105](../../lib/screens/tools/gpa_calculator_screen.dart#L47-L105) · [lib/screens/tools/gpa_calculator_screen.dart L184–237](../../lib/screens/tools/gpa_calculator_screen.dart#L184-L237) |
| 3 | Grade scale | [lib/core/utils/gpa_scale.dart L23–44](../../lib/core/utils/gpa_scale.dart#L23-L44) |
| 4 | Book search | [lib/providers/library_provider.dart L1–199](../../lib/providers/library_provider.dart#L1-L199) · [lib/services/library_api_service.dart L23–114](../../lib/services/library_api_service.dart#L23-L114) · [lib/screens/tools/library_screen.dart L1–476](../../lib/screens/tools/library_screen.dart#L1-L476) |

## Boundaries

- **Course storage** — The course provider restores the previous state when storage raises an error.
- **Library search** — Old responses are ignored. A user can choose offline samples after a search failure.
