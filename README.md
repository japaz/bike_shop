# README

# Data Model

The application uses a relational database model designed to support Marcus's customizable bicycle shop, with flexibility to extend to other products in the future.

## Entity Relationship Overview

The database is structured around several key concepts:
- Products (bicycles, potentially skis or surfboards)
- Parts (components of products like frames, wheels)
- Options (specific choices for each part)
- Constraints between options (rules about valid combinations)
- Conditional pricing (price adjustments based on combinations)
- Shopping cart functionality

## Database Tables

### Products
Represents main product types like bicycles, potentially expandable to skis, surfboards, etc.

| Field        | Type      | Description                              |
|--------------|-----------|------------------------------------------|
| id           | integer   | Primary key                              |
| name         | string    | Product name (e.g., "Mountain Bike")     |
| description  | text      | Detailed product description             |
| active       | boolean   | Whether product is available for purchase|

**Associations:**
- Has many parts
- Has many cart items

### Parts
Represents component parts of products that customers can customize.

| Field         | Type      | Description                              |
|---------------|-----------|------------------------------------------|
| id            | integer   | Primary key                              |
| product_id    | integer   | Foreign key to products                  |
| name          | string    | Part name (e.g., "Frame", "Wheels")      |
| description   | text      | Detailed part description                |
| required      | boolean   | Whether customer must select an option   |
| display_order | integer   | Ordering for UI display                  |

**Associations:**
- Belongs to a product
- Has many options

**Purpose:**
Parts allow Marcus to define what components of a product can be customized. The required flag ensures customers select necessary components, while optional parts can be skipped. Display order helps organize the customization flow in the UI.

### Options
Represents specific choices for each part.

| Field       | Type      | Description                              |
|-------------|-----------|------------------------------------------|
| id          | integer   | Primary key                              |
| part_id     | integer   | Foreign key to parts                     |
| name        | string    | Option name (e.g., "Full-suspension")    |
| base_price  | decimal   | Standard price of this option            |
| in_stock    | boolean   | Whether option is currently available    |

**Associations:**
- Belongs to a part
- Has many cart item selections
- Has many conditional prices
- Has many reverse conditional prices
- Has many source constraints and target constraints

**Purpose:**
Options are the actual choices customers make (e.g., "Full-suspension frame" or "Red rim color"). The in_stock flag allows Marcus to mark options as temporarily unavailable without removing them. Each option has a base price that contributes to the total product cost.

### Option Constraints
Models rules about valid/invalid combinations of options.

| Field            | Type     | Description                               |
|------------------|----------|-------------------------------------------|
| id               | integer  | Primary key                               |
| source_option_id | integer  | Foreign key to the option creating rule   |
| target_option_id | integer  | Foreign key to the affected option        |
| constraint_type  | string   | Type of constraint (requires/excludes)    |

**Associations:**
- Belongs to source option
- Belongs to target option

**Purpose:**
This table implements Marcus's requirement that some combinations are prohibited. For example:
- A "requires" constraint: Mountain wheels require a full-suspension frame
- An "excludes" constraint: Fat bike wheels exclude red rim color

The constraint_type enum allows both dependency (requires) and exclusion (excludes) rules.

### Conditional Prices
Models price dependencies between options.

| Field                | Type     | Description                                |
|----------------------|----------|--------------------------------------------|
| id                   | integer  | Primary key                                |
| option_id            | integer  | Foreign key to the option being priced     |
| conditional_option_id| integer  | Foreign key to the condition option        |
| override_price       | decimal  | Price when both options are selected       |

**Associations:**
- Belongs to option
- Belongs to conditional option (also an option)

**Purpose:**
This table implements Marcus's requirement for prices that depend on combinations. For example, a matte finish might cost 50 EUR on a full-suspension frame but only 35 EUR on a diamond frame. The override_price replaces the base_price of the option when the conditional option is also selected.

### Carts
Represents a customer's shopping session.

| Field         | Type     | Description                                |
|---------------|----------|--------------------------------------------|
| id            | integer  | Primary key                                |
| email         | string   | Customer email (if provided)               |
| session_token | string   | Unique token for anonymous sessions        |

**Associations:**
- Has many cart items
- Has many products through cart items

**Purpose:**
The cart tracks a customer's shopping session, either anonymously via session_token or associated with an email. This allows both guest checkout and registered user functionality.

### Cart Items
Represents a specific product in a cart, with its customizations.

| Field      | Type     | Description                               |
|------------|----------|-------------------------------------------|
| id         | integer  | Primary key                               |
| cart_id    | integer  | Foreign key to carts                      |
| product_id | integer  | Foreign key to products                   |

**Associations:**
- Belongs to cart
- Belongs to product
- Has many cart item selections
- Has many options through cart item selections

**Purpose:**
Each cart item represents one customized product the customer is purchasing. The actual customization choices are stored in the cart_item_selections table.

### Cart Item Selections
Stores the specific options a customer has selected for a cart item.

| Field             | Type     | Description                               |
|-------------------|----------|-------------------------------------------|
| id                | integer  | Primary key                               |
| cart_item_id      | integer  | Foreign key to cart items                 |
| option_id         | integer  | Foreign key to the selected option        |

**Associations:**
- Belongs to cart item
- Belongs to option

**Purpose:**
This table records which specific options were selected for each cart item.

## Key Design Decisions

1. **Flexibility for Future Products**: The data model separates products, parts, and options, allowing Marcus to add new product types beyond bicycles.

2. **Complex Pricing Logic**: Conditional prices handle the requirement where option prices depend on other selections.

3. **Constraint System**: Option constraints implement both dependency and exclusion rules between options.

4. **Inventory Management**: The in_stock flag on options allows temporarily marking items as unavailable.

5. **Selection Validation**: The cart_item model validates selections against constraints to ensure only valid combinations can be purchased.

# Main User Actions

Below are the main actions users would take on this e-commerce website:

## 1. Product Browsing

**Description**: Users begin by browsing available product categories (initially bicycles, with future expansion to skis, surfboards, etc.).

**Key Interactions**:
- View product listing page showing available bicycle types
- Filter products by features and the range of price
- Sort products by popularity, price, or newest arrivals
- View product details including descriptions and starting prices

**Technical Implementation**:
- Products are fetched from the `products` table where `active = true`
- Frontend displays each product with basic information and a "Customize" button

## 2. Product Customization

**Description**: This is the core functionality of Marcus's shop - allowing customers to configure their bicycle by selecting options for each part.

**Key Interactions**:
- Select from available options for each required part (frame type, wheels, etc.)
- View real-time price updates as options are selected
- See availability status (in-stock vs. out-of-stock) for each option
- Navigate between different customization steps in a guided process
- Receive immediate feedback about invalid combinations

**Technical Implementation**:
- The system loads all parts (`parts` table) for the selected product in the specified `display_order`
- For each part, it displays available options (`options` table) with prices and stock status
- When a user selects an option, the system:
  - Updates the price using either `base_price` or `override_price` from `conditional_prices` if applicable
  - Applies constraints from `option_constraints` to disable incompatible options
  - Validates that all required parts have selections
- The UI highlights which parts are required vs. optional

## 3. Cart Management

**Description**: Users can add customized bicycles to their cart, review selections, and manage cart contents.

**Key Interactions**:
- Add customized product to cart
- View cart contents with all customization details
- Remove items from cart
- Return to customization to edit an existing cart item
- See cart subtotal and estimated total

**Technical Implementation**:
- When adding to cart, the system:
  - Creates a `cart` if one doesn't exist for the session
  - Creates a new `cart_item` linked to the selected product
  - Creates `cart_item_selections` for each selected option
  - Validates all selections against constraints before saving
- Cart view displays each item with its customizations and calculated price
- Edit functionality loads the existing selections back into the customization interface

## 4. Checkout Process

**Description**: Users proceed through a streamlined checkout to complete their purchase.

**Key Interactions**:
- Enter shipping information
- Select shipping method
- Enter payment details
- Review order summary with all customization details
- Confirm and place order
- Receive order confirmation

**Technical Implementation**:
- The checkout process validates that:
  - All selected options are still in stock
  - All required parts have valid selections
  - All constraint rules are satisfied
- Order confirmation includes detailed breakdown of the customizations

## 5. Account Management

**Description**: Users can create accounts to save their information and track orders.

**Key Interactions**:
- Register for an account
- Log in to existing account
- View order history with customization details
- Save favorite configurations
- Track order status
- Update personal information and preferences

**Technical Implementation**:
- Anonymous carts (identified by `session_token`) can be associated with user accounts upon registration/login
- Order history displays detailed customization information from past purchases
- Saved configurations allow users to quickly re-order favorite builds
- The model for account management has not been included in the initial implementation but can be added as needed

## 6. Product Information and Support

**Description**: Users can access information about products, parts, and get help with their purchase.

**Key Interactions**:
- View detailed descriptions of bicycle parts and options
- Access comparison tools between different configurations
- View educational content about bicycle components
- Contact customer support with questions about customization
- Access FAQs about product compatibility and recommendations

**Technical Implementation**:
- Product pages include detailed information from the `products`, `parts`, and `options` tables
- Compatibility information is derived from the `option_constraints` table
- A recommendation engine wcould be implemented to suggest popular or complementary options based on user selections

## 7. Price Calculation and Review

**Description**: Throughout the process, users need clear visibility into how their selections affect pricing.

**Key Interactions**:
- See real-time price updates during customization
- View by item breakdown of component prices
- Understand price adjustments based on option combinations
- Review total actual price of each option before adding to cart

**Technical Implementation**:
- Prices are calculated using:
  - Base prices from the `options` table
  - Override prices from the `conditional_prices` table when applicable
- The system recalculates total price whenever:
  - A new option is selected
  - An option is changed
  - Constraints cause automatic selection/deselection

# Product Page

## UI Presentation

The product customization page is the core of Marcus's bicycle shop experience, presenting a clear and intuitive interface for customers to build their custom bicycle. The UI should be designed with the following elements and principles:

### 1. Visual Layout

- **Step-based Navigation**: The customization process is divided into logical steps based on part categories (Frame, Wheels, Components, Finish, etc.), with clear navigation between steps.
- **Two-panel Design**:
  - Left panel: Selection interface with parts and options
  - Right panel: Real-time visualization of the bicycle with selected options and a running price total
- **Mobile-responsive Design**: The interface adapts seamlessly to different screen sizes while maintaining usability.

### 2. Part Selection Interface

- **Hierarchical Organization**: Parts are grouped and ordered according to their `display_order` to guide users through a logical customization flow.
- **Card-based Option Selection**: Each option is presented as a selectable card with:
  - Option name and description
  - Visual representation (image) (not included in the model for clarity)
  - Price (clearly marked as base price or adjusted price)
  - Stock status indicator
  - Selection state (selected/unselected)
- **Required Part Indicators**: Clear visual cues distinguish required parts from optional ones.
- **Constraint Feedback**: Visual indicators show when options are:
  - Required by previous selections (highlighted)
  - Incompatible with previous selections (disabled with explanation)
  - Available but might impact other selections (with informational tooltip)

### 3. Real-time Feedback Elements

- **Dynamic Price Calculator**: A prominent display showing:
  - By item breakdown of selected options with prices
  - Any conditional price adjustments clearly marked
  - Running total updated in real-time as selections change
- **Compatibility Warnings**: Clear notifications when selections create constraints on other parts
- **Inventory Status**: Visual indicators when selected options are low in stock or out of stock (if a stock quantity system is implemented)
- **Completion Progress**: Visual indicator showing progress through the customization steps

### 4. User Assistance Features

- **Guided Help**: Contextual tooltips explaining each part's function and importance
- **Recommendation System**: Suggestions for popular or complementary options based on current selections
- **Comparison Tool**: Ability to compare different options for the same part
- **Save Configuration**: Option to save the current configuration for later

## Calculating Available Options

The availability of options depends on user selections and defined constraints. The current `OptionvAvailabilityService` class already implements this logic:

### Option Availability Process Flow

1. **Initialization**:
   - Load current user selections from cart
   - Gather all related options, constraints, and conditional prices

2. **For Each Option**:
   - Check if it's in stock
   - Determine if it's excluded by any constraints from already selected options
   - Determine if it's required by any constraints from already selected options
   - Calculate its adjusted price based on current selections

3. **Presentation Logic**:
   - Options that are excluded by constraints are disabled in the UI with explanatory tooltips
   - Options that are required by constraints are highlighted or auto-selected
   - Out-of-stock options are marked accordingly but still visible
   - Part groups are marked as "complete" when a valid selection is made for required parts

4. **Real-time Updates**:
   - When a user selects an option, the availability of all other options is recalculated
   - The UI is updated to reflect the new state of available options
   - The price calculation is updated to reflect the new selections

## Price Calculation

The price calculation is currently handled in the `CartItem#total_price` method, which calculates the total price based on selected options and any conditional price adjustments.

### Price Calculation Process

1. **Base Price Aggregation**:
   - Start with the sum of base prices for all selected options

2. **Conditional Price Adjustments**:
   - Identify conditional price rules that apply to the current selection combinations
   - For each applicable rule:
     - Subtract the original base price of the affected option
     - Add the conditional override price instead

3. **Validation**:
   - Verify that all selected combinations satisfy constraint rules
   - Return nil or error if constraints are violated

### Frontend Integration

To enhance the user experience, the price calculation should be integrated into the frontend as follows:

1. **Real-time Price Updates**:
   - Use reactive UI patterns (e.g., React, Vue.js) to update prices immediately as selections change
   - Make API calls to the backend to ensure accurate pricing with complex business rules

2. **Price Breakdown Display**:
   - Show itemized list of selected options with their individual prices
   - Clearly mark any conditional price adjustments
   - Display running total that updates with each selection

3. **Price History**:
   - Optionally track how price changes as selections are made
   - Allow users to understand how each selection impacts the total price

## Implementation Recommendations

1. **Implement Caching for Performance**:
   - Cache availability and price calculations where appropriate
   - Invalidate cache when selections change

2. **Add Frontend Data Layer**:
   - Implement a state management solution (Redux, Zustand, etc.) to track user selections
   - Use reactive principles to update UI elements when selections change

3. **Enhance Error Handling**:
   - Provide clear feedback when invalid combinations are attempted
   - Guide users toward valid combinations with helpful suggestions

4. **Consider Precomputation**:
   - For products with a manageable number of options, consider precomputing valid combinations
   - Store these combinations for quick lookup during the customization process

5. **Implement Analytics**:
   - Track which options are popular and which combinations are frequently selected
   - Use this data to improve recommendations and possibly adjust pricing

# Add to Cart Action

## User Interaction Flow

When a customer clicks the "Add to Cart" button after customizing their bicycle:

1. **Request Processing**:
    - The frontend sends an API request containing:
        - Product ID (bicycle type)
        - Array of selected option IDs

2. **Validation Layer**:
    - Backend validates the selection is complete (all required parts have options)
    - Verifies all selected option combinations satisfy constraint rules
    - Checks inventory availability for all selected options
    - If any validation fails, returns appropriate error messages

3. **Cart Management**:
    - For new customers, creates a cart associated with:
        - User account (if logged in)
        - Session token (for anonymous users)
    - For returning customers, retrieves their existing cart

4. **Cart Item Creation**:
    - Creates a new `cart_item` record with:
        - Reference to the cart
        - Selected product (bicycle)
        - Final calculated price
    - Associates all selected options through `cart_item_options` join records

## Database Persistence

The following data is persisted when adding an item to cart:

```
carts
├── id
├── email (nullable for guest users)
├── session_token (for anonymous sessions)

cart_items
├── id
├── cart_id
├── product_id

cart_item_options
├── id
├── cart_item_id
├── option_id
```

## Technical Implementation

1. **API Communication**:
    - Frontend submits a `POST` request to `/api/cart_items` endpoint
    - Request contains product ID and array of option IDs
    - Backend responds with updated cart information or validation errors

2. **Price Calculation**:
    - The system uses `CartItem#total_price` to calculate the final price by:
        - Summing base prices of all selected options
        - Applying any conditional price adjustments based on option combinations

3. **Constraint Enforcement**:
    - All selected options are validated against the `option_constraints` rules
    - System ensures no incompatible combinations are allowed in the cart

4. **Inventory Management**:
    - The system verifies all selected options are in stock
    - If any option is unavailable, the cart addition is blocked

5. **Response Handling**:
    - Success: Returns updated cart with item count, total price, and item details
    - Error: Returns specific validation errors with clear messages

# Administrative Workflows

## Authentication & Authorization

1. **Authentication System**:
    - JWT (JSON Web Tokens) for stateless authentication between frontend and backend
    - Role-based access control with at least and admin role and end customer roles
    - Secure password storage using bcrypt with proper salting

2. **Frontend-Backend Communication**:
    - Frontend stores JWT in secure HTTP-only cookies
    - Each API request includes the JWT in the Authorization header
    - Backend middleware validates JWT and authorizes access to protected routes

3. **Security Measures**:
    - CSRF protection for form submissions
    - Rate limiting on authentication endpoints
    - Short-lived tokens with refresh token rotation
    - Failed login attempt tracking and temporary lockouts

```
POST /api/auth/login
{
  "email": "marcus@bikeshop.com",
  "password": "secure_password"
}

Response:
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5...",
  "user": {
    "id": 1,
    "name": "Marcus",
    "role": "admin"
  }
}
```

## Product Management

1. **Product CRUD Operations**:
    - Create new product categories (bicycles, skis, etc.)
    - Define required and optional parts for each product
    - Manage product visibility and availability

2. **Part Management**:
    - Add/edit parts for each product type
    - Set part requirements (required vs optional)
    - Manage part display order in the customization UI

3. **Option Management**:
    - Add/edit/remove options for each part
    - Upload option images and descriptions
    - Set base pricing for each option

## Inventory Management

1. **Stock Control**:
    - Toggle in_stock status for options
    - An improvement could be to have stock quantities for better inventory tracking
    - Receive low stock alerts when options reach threshold levels

2. **Stock History**:
    - Track stock movements (in/out)
    - View historical stock levels
    - Export inventory reports

## Constraint Management

1. **Option Constraint Editor**:
    - Visual interface for defining constraints between options
    - Create "requires" rules (e.g., mountain wheels require full-suspension frame)
    - Create "excludes" rules (e.g., fat bike wheels exclude red rim color)
    - Validate constraint integrity to prevent circular dependencies

2. **Constraint Testing**:
    - Preview how constraints affect the customer experience
    - Validate that all required parts can have at least one valid option

## Price Management

1. **Base Price Management**:
    - Set and update base prices for individual options
    - Bulk update prices with percentage adjustments

2. **Conditional Price Rules**:
    - Create complex pricing rules for option combinations
    - Define price adjustments based on multiple selection criteria
    - Preview calculated prices for different combinations

## Order Management (not defined in the model)

1. **Order Processing**:
    - View incoming orders with complete customization details
    - Update order status (received, processing, shipped, delivered)
    - Generate packing lists with build instructions

2. **Customer Communication**:
    - Send order updates to customers
    - Handle order modifications or cancellations
    - Manage refunds or exchanges

## Analytics Dashboard (not defined in the model)

1. **Sales Analytics**:
    - Track revenue by product type and time period
    - Analyze popular option combinations
    - Identify high-margin vs. high-volume products

2. **Customer Insights**:
    - View customer purchase history
    - Track abandoned carts and customization sessions
    - Identify opportunities for personalized marketing

## Technical Implementation

1. **Backend Structure**:
   ```ruby
   # Admin controllers with authorization
   class Admin::BaseController < ApplicationController
     before_action :authenticate_admin!
     
     private
     
     def authenticate_admin!
       token = request.headers['Authorization']&.split(' ')&.last
       payload = JwtService.decode(token)
       @current_admin = User.find(payload['user_id'])
       
       unless @current_admin&.admin?
         render json: { error: 'Unauthorized' }, status: :unauthorized
       end
     end
   end
   
   class Admin::ProductsController < Admin::BaseController
     # Admin-only product management endpoints
   end
   ```

2. **Frontend Architecture**:
    - Admin SPA (Single Page Application) separate from customer-facing store
    - Protected routes requiring authentication
    - Role-based component rendering
    - API service layer with authentication headers

3. **Audit Logging**:
    - Track all administrative actions for security and compliance
    - Log user, action, timestamp, and affected records
    - Provide audit log viewer for administrators

# New Product Creation

## Required Information

To create a new product in Marcus's shop (such as a new bicycle model or an entirely new product category like skis), the following information is required:

1. **Base Product Details**:
    - Name (e.g., "Mountain Bike Pro", "Alpine Skis")
    - Description (detailed product information)
    - Active status (whether product is available for purchase)

2. **Part Definitions**:
    - List of customizable parts for this product
    - For each part:
        - Name (e.g., "Frame", "Wheels", "Bindings")
        - Description
        - Required flag (whether customer must select an option)
        - Display order (sequence in the customization UI)

3. **Options for Each Part**:
    - For each part, multiple options with:
        - Name (e.g., "Full-suspension", "Diamond")
        - Base price
        - Stock availability

4. **Constraint Rules**:
    - Any compatibility rules between options
    - Which options require or exclude other options

5. **Conditional Pricing Rules**:
    - Any special pricing based on option combinations
    - Override prices for specific combinations

## Database Changes

When a new product is created, the following database changes occur:

1. **Products Table**:
    - New record inserted with product details (name, description, active status)

2. **Parts Table**:
    - Multiple new records for each part of the product
    - Each linked to the product via product_id
    - Includes name, description, required flag, and display order

3. **Options Table**:
    - Multiple new records for each option of each part
    - Each linked to its part via part_id
    - Includes name, base_price, and in_stock status

4. **Option Constraints Table**:
    - Records defining rules between options
    - Each constraint links a source_option_id with a target_option_id
    - Specifies constraint_type (requires/excludes)

5. **Conditional Prices Table**:
    - Records defining special pricing rules
    - Links option_id with conditional_option_id
    - Specifies override_price when both options are selected

## Implementation Workflow

The product creation process typically follows this workflow in the admin interface:

1. **Create Base Product**:
    - Admin enters basic product information
    - System creates record in the `products` table

2. **Define Parts**:
    - Admin adds each customizable part
    - Sets whether each part is required
    - Arranges display order
    - System creates records in the `parts` table

3. **Add Options for Each Part**:
    - Admin defines available choices for each part
    - Sets base prices and stock status
    - System creates records in the `options` table

4. **Define Constraints**:
    - Admin configures compatibility rules
    - Sets which options require or exclude others
    - System creates records in the `option_constraints` table

5. **Configure Conditional Pricing**:
    - Admin sets up special pricing rules
    - Defines price adjustments for option combinations
    - System creates records in the `conditional_prices` table

6. **Preview and Publish**:
    - Admin previews the product customization flow
    - Verifies all constraints work correctly
    - Validates pricing calculations
    - Sets product to active when ready for customers

# Adding a New Rim Color Option

## Administrative UI Workflow

Marcus can add a new rim color through the admin panel's option management interface:

1. **Navigate to Option Management**:
    - Log in to the admin portal
    - Go to Products > Parts > Options
    - Find and select the "Wheels" part (or the appropriate part containing rim options)

2. **Create New Option**:
    - Click "Add New Option" button
    - Fill in the option details form:
        - Name: "Blue Anodized Rim" (or desired color name)
        - Base price: Enter the price for this rim color (e.g., €45.00)
        - In stock: Toggle to "Yes"

3. **Configure Constraints** (if applicable):
    - Navigate to the "Constraints" tab
    - Add any required constraints:
        - "Excludes" constraints if this rim color is incompatible with certain frames
        - "Requires" constraints if this rim color only works with specific components

4. **Configure Conditional Pricing** (if applicable):
    - Navigate to the "Conditional Pricing" tab
    - Set special pricing rules if the rim color should be priced differently when combined with specific options
    - Example: Blue rims might cost €35 instead of €45 when paired with a blue frame

5. **Preview and Publish**:
    - Use the preview function to see how the new rim color appears in the customization flow
    - Verify that constraints work properly
    - Set to "Active" status when ready to make available to customers

## Database Changes

When the new rim color is added, the following database changes occur:

1. **Options Table**:
    - A new record is created with:
        - `part_id`: ID of the Wheels part
        - `name`: "Blue Anodized Rim"
        - `base_price`: 45.00
        - `in_stock`: true

2. **Option Constraints Table** (if applicable):
    - New records for any constraints involving this rim color:
        - If it excludes certain frame options: `{source_option_id: [new_rim_id], target_option_id: [incompatible_frame_id], constraint_type: 'excludes'}`
        - If it requires specific components: `{source_option_id: [new_rim_id], target_option_id: [required_component_id], constraint_type: 'requires'}`

3. **Conditional Prices Table** (if applicable):
    - New records for any special pricing rules:
        - Example: `{option_id: [new_rim_id], conditional_option_id: [blue_frame_id], override_price: 35.00}`

After these changes, the new rim color will appear as an option in the customer-facing product customization interface when customers are selecting wheel options.

# Setting Prices in the Customization System

## Standard Option Pricing

### Administrative UI

1. **Navigate to Option Management**:
    - Log in to the admin portal
    - Go to Products > Parts > Options
    - Find the part containing options to price (e.g., "Wheels")

2. **Edit Base Prices**:
    - Select an option to edit (e.g., "Carbon Wheels")
    - Use the price input field to set/update the base price
    - Save changes
    - Optionally use bulk editing features for updating multiple option prices simultaneously

3. **Price History Tracking**:
    - View price change history for each option
    - See when prices were last updated and by whom
    - Optionally schedule future price changes

### Database Changes

When Marcus updates a standard option price:

1. **Options Table**:
    - The `base_price` field is updated for the specific option record
   ```
   UPDATE options SET base_price = 150.00 WHERE id = 123;
   ```

## Conditional Pricing for Option Combinations

### Administrative UI

1. **Navigate to Conditional Pricing**:
    - Access the dedicated "Conditional Pricing" section in the admin portal
    - Select the product to manage combination pricing for

2. **Combination Builder Interface**:
    - Step 1: Select the primary option to price (e.g., "Carbon Wheels")
    - Step 2: Select the conditional option(s) that trigger special pricing (e.g., "Carbon Frame")
    - Step 3: Set the override price that applies when these options are selected together
    - Step 4: Save the conditional price rule

3. **Visualization Tools**:
    - Matrix view showing all option combinations with their effective prices
    - Highlighting of combinations with special pricing rules
    - Filter and search capabilities for managing many combinations

4. **Bulk Operations**:
    - Apply percentage adjustments to groups of conditional prices
    - Copy pricing rules between similar products
    - Import/export pricing rules via CSV

### Database Changes

When Marcus creates or updates a conditional price:

1. **Conditional Prices Table**:
    - A new record is created or existing one updated:
   ```
   option_id: 123 (Carbon Wheels)
   conditional_option_id: 456 (Carbon Frame)
   override_price: 120.00 (special price when both are selected)
   ```

## Price Calculation Logic

The system uses this logic to calculate prices during customization:

1. Start with the sum of base prices for all selected options
2. Check for any applicable conditional pricing rules
3. For each applicable rule, replace the base price of the affected option with its override price
4. Present the final calculated price to the customer

### Example Calculation

If a customer selects:
- Carbon Frame (base price: €200)
- Carbon Wheels (base price: €150)
- Red Paint (base price: €50)

And there's a conditional price rule:
- When Carbon Wheels are chosen with Carbon Frame, wheels cost €120 instead of €150

The final calculation would be:
€200 (frame) + €120 (wheels with conditional price) + €50 (paint) = €370 total