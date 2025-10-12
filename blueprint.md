# Project Blueprint: SOSERTI Inventory Management

## Overview

This document outlines the architecture, features, and implementation details of the SOSERTI Inventory Management application. The goal of this project is to provide a comprehensive and user-friendly tool for managing product inventory, sales, and reporting.

## Implemented Styles, Designs, and Features

### Core Functionality

*   **Product Management:**
    *   Add, edit, and delete products.
    *   Track product details such as SKU, name, description, price, and stock.
    *   Image uploads for each product.
*   **Inventory Control:**
    *   Real-time stock updates.
    *   Stock level indicators (adequate, low, out of stock).
*   **User Authentication:**
    *   Secure login with Firebase Authentication.
    *   Google Sign-In integration.
*   **Reporting:**
    *   Dashboard with key performance indicators (KPIs).
    *   Charts for visualizing sales data and trends.

### Technical Implementation

*   **Framework:** Flutter
*   **Backend:** Firebase (Firestore, Firebase Storage, Firebase Authentication)
*   **State Management:** Provider
*   **Routing:** go_router
*   **UI Libraries:**
    *   `google_fonts` for typography.
    *   `fl_chart` for charts.
    *   `font_awesome_flutter` for icons.
    *   `cached_network_image` for optimized image loading.

## Current Task: Performance Optimization

### Plan

1.  **Resolve Dependency Conflicts:**
    *   Update all Firebase and other dependencies to their latest compatible versions.
    *   Temporarily remove the `firebase_ai` package due to a versioning conflict.
2.  **Address Lighthouse Report Issues:**
    *   **Accessibility:**
        *   Add a `lang` attribute to the `<html>` tag in `web/index.html`.
        *   Ensure the `<meta name="viewport">` tag is correctly configured.
    *   **SEO:**
        *   Create a `robots.txt` file in the `web` directory to allow all crawlers.
        *   Update the `<title>` in `web/index.html` to be more descriptive.
    *   **Performance:**
        *   Replace `Image.network` with `CachedNetworkImage` to implement image caching and improve image loading performance.

### Steps Taken

*   Updated `pubspec.yaml` with the latest package versions.
*   Removed the `firebase_ai` package.
*   Ran `flutter pub get` to fetch the new dependencies.
*   Updated `web/index.html` with the `lang` attribute, viewport settings, and a descriptive title.
*   Created `web/robots.txt`.
*   Added the `cached_network_image` package.
*   Replaced `Image.network` with `CachedNetworkImage` in `lib/vistas/productos/productos_vista.dart`.
