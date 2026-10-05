# Shared Bottom Navigation

Approved by the user's request: landscape must use the same bottom bar as portrait.

Remove AppShell's width-based NavigationRail branch. Use the existing accessible
five-item AppBottomNavigationBar at every width/orientation, with its current
safe-area and label sizing. Keep one Scaffold/navigation subtree during rotation
so selected tab and branch state remain mounted.

No route, tab, callback, data or business-rule changes. Existing showNavigation
and learning-focus guards still hide navigation during immersive flows.

Update router expectations and rotation coverage. Quick pass: formatter and
diff check only; no test/analyzer/build/device or rendered verification run.
