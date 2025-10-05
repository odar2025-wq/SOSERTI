# Plan de Desarrollo: Gestión de Inventarios SOSERTI

## Visión General

Este documento detalla el plan para desarrollar una aplicación móvil multiplataforma en Flutter para la gestión de inventarios de SOSERTI. La aplicación utilizará Firebase para la base de datos y autenticación, y seguirá una arquitectura MVC con Provider para el manejo de estado, nombrando todas las variables en español.

---

## Arquitectura y Tecnologías

*   **Framework:** Flutter
*   **Lenguaje:** Dart
*   **Base de Datos:** Firebase Firestore
*   **Autenticación:** Firebase Authentication
*   **Gestión de Estado:** Provider (actuando como Controlador en MVC)
*   **Navegación:** GoRouter
*   **Almacenamiento Local:** SharedPreferences (para tema y configuraciones)
*   **Arquitectura Principal:** MVC (Modelos, Vistas, Controladores/Proveedores)
*   **Convención de Nombres:** Todas las variables y campos en español.

---

## Progreso y Fases del Desarrollo (Metodología Scrum)

### Fase 1: Planificación y Configuración Inicial
**Estado: ✅ Completado**
*   **Tareas Realizadas:**
    *   Configuración del entorno de desarrollo.
    *   Creación de la estructura de carpetas del proyecto (modelos, vistas, proveedores, servicios).
    *   Inicialización de dependencias clave (`firebase_core`, `cloud_firestore`, `provider`, `go_router`, etc.).
    *   Implementación de la navegación básica con GoRouter.
    *   Creación de `main.dart` con la inicialización de Firebase y los `Providers` principales.

### Fase 2: Análisis y Diseño de la Arquitectura
**Estado: 🚧 En Progreso**
*   **Objetivo:** Diseñar el esquema de datos, repositorios y controladores.
*   **Tareas Realizadas:**
    *   ✅ **Diseño de Esquema y Modelos:** Se definieron y crearon los modelos para `Producto`, `Usuario` y `MovimientoHistorial` en `lib/modelos/`.
    *   ✅ **Servicio de Firestore:** Se implementó `firestore_service.dart` para las operaciones CRUD en la base de datos.
    *   ✅ **Servicio de Autenticación:** Se implementó `auth_service.dart` para la lógica de inicio de sesión, registro y actualización de perfil.
    *   ✅ **Proveedor de Autenticación:** Se creó `auth_provider.dart` para conectar el servicio de autenticación con la UI.
    *   ✅ **Proveedor de Tema:** Se creó `theme_provider.dart` para manejar el estado del tema (claro/oscuro).
    *   ✅ **Corrección de Inconsistencias (Agregado en Proceso):** Se solucionaron múltiples errores de inconsistencia entre los modelos en español y las llamadas en inglés en los archivos: `auth_provider.dart`, `producto_detalle_vista.dart`, `perfil_vista.dart` y `drawer_menu.dart`.
    *   ✅ **Mejora del `DrawerMenu` (Agregado en Proceso):** Se refactorizó el menú lateral para usar `AuthProvider` y mejorar la experiencia de usuario en la navegación.
*   **Tareas Pendientes Inmediatas:**
    *   ⏳ **Crear `InventarioProvider`:** Crear el controlador que manejará la lógica de filtros y ordenamiento para la vista de inventario. (**Justo lo que estábamos haciendo**).
    *   ⏳ **Refactorizar `InventarioVista`:** Convertir la vista en un `StatelessWidget` que utilice el `InventarioProvider`.

### Fase 3: Desarrollo de Funcionalidades Principales
**Estado: ⏳ Pendiente**
*   **Objetivo:** Implementar la UI y lógica de negocio core.
*   **Tareas Pendientes:**
    *   Desarrollar las vistas faltantes (Splash, Login, Home, etc.) replicando los diseños.
    *   Implementar autenticación completa (Registro con validación, Recuperación de contraseña, Google Sign-In).
    *   Crear la función de prepoblado de datos para Firestore.
    *   Implementar el historial de auditoría por producto.

### Fase 4: Pruebas y Optimización
**Estado: ⏳ Pendiente**
*   **Objetivo:** Validar funcionalidad, rendimiento y fidelidad al diseño.

### Fase 5: Implementación, IA y Despliegue
**Estado: ⏳ Pendiente**
*   **Objetivo:** Integrar funcionalidades de IA y desplegar la aplicación.

---

## Siguiente Paso Inmediato

De acuerdo con el plan, el siguiente paso es **finalizar la refactorización de la sección de inventario**, lo que implica:
1.  **Crear `lib/proveedores/inventario_provider.dart`**.
2.  **Reescribir `lib/vistas/inventario_vista.dart`** para que use dicho `provider`.

Esto completará un hito importante de la Fase 2 y nos dejará con una base de código limpia y eficiente para continuar.
