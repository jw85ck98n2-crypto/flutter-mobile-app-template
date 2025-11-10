flowchart TD
  A[Splash Screen]
  A --> B{User logged in}
  B -- yes --> C[Main App Shell]
  B -- no --> D[Login Screen]
  D --> B
  C --> E[Home Tab]
  C --> F[Demo Tab]
  C --> G[Settings Tab]