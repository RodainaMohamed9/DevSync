# Compact Explore and photo preference

The Explore header is compact; source and difficulty filters share a row on normal mobile widths. Search/filter semantics and create-project navigation are unchanged.

The previous photo switch depended on a separate Firestore document read. A denied photo read left the control disabled. The profile visibility endpoint now atomically writes `uploadedPhotoShared` (a boolean only) into the public profile and creates/deletes the separate photo document. Existing profiles are migrated by Update public profile; the prior photo consent is preserved, not silently enabled. An explicit enable without a valid uploaded photo fails with an actionable error. Actual image data stays separate.

Deploy the backend first, then publish the Firestore rules from the previous Consistent Routes & Public Profile Fix if not already deployed. This update does not change the rules. Test enable, disable, refresh, and visibility using two verified accounts. Flutter SDK and live Firebase were not available for validation in the build environment.
