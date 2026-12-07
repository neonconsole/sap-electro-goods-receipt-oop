# Electric Warehouse Goods Receipt

An application for receiving goods in an electrical warehouse against existing purchase orders. It started as a classic procedural ABAP program and was refactored into object-oriented ABAP as the final project of an OO ABAP course. A single order can be received in several deliveries, and the application updates the order status after each receipt.

The original procedural version of the application is available in the repository [sap-electro-goods-receipt](https://github.com/neonconsole/sap-electro-goods-receipt).

## What the application does

The user selects an order, enters the products and quantities that actually arrived, and submits the receipt. Before anything is saved, the application checks that the product belongs to the order, that the quantity is greater than zero and that it does not exceed the quantity still outstanding. If the order is received in parts, its status is PARTIAL until the whole quantity has arrived, and then it changes to COMPLETED.

There is also an order status report, built with SALV, in which orders can be filtered and sorted and the items of a selected order are shown in a popup. Orders, products and manufacturers are maintained through the standard table maintenance dialogs, which are available from the Administration menu.

## Architecture

The application is split into four layers: view, controller, business logic and data access. A layer only calls the layer directly below it, and it does so through an interface, so a class never depends on the concrete implementation of its neighbour. The two programs, `ZKOF6_R_MAIN_OO` and `ZKOF6_R_ORDER_STATUS`, are only entry points that start a controller.

| Layer | What it does | Classes (prefix `ZKOF6_CL_`) |
|---|---|---|
| View | Shows data on the screen and passes user actions to the controller. It contains no decisions. | `RECEIPT_VIEW`, `ORDERS_VIEW`, `MAINTENANCE_VIEW` |
| Controller | Controls the flow of the application. It also creates the concrete objects and wires them together, so it plays the role of the composition root. | `RECEIPT_CONTROLLER`, `ORDER_CONTROLLER` |
| Business logic | Contains the receipt rules, the validation, order locking, transaction control and the domain objects. | `RECEIPT_SERVICE`, `RECEIPT_VALIDATOR`, `ORDER`, `RECEIPT`, `ORDER_STATUS`, `ORDER_LOCK`, `TRANSACTION` |
| Data access | Holds all SQL statements. No other class reads or writes the database tables. | `ORDER_REPOSITORY`, `RECEIPT_REPOSITORY`, `PRODUCT_REPOSITORY` |

Errors are represented by eight exception classes: the abstract `ZKOF6_CX_ERROR` and seven subclasses for specific situations. In total the project has 15 classes, 8 exception classes, 9 interfaces and 3 ABAP Unit test classes.

### Design patterns

- Repository - the SQL statements are hidden behind the interfaces `ZKOF6_IF_ORDER_REPOSITORY`, `ZKOF6_IF_RECEIPT_REPOSITORY` and `ZKOF6_IF_PRODUCT_REPOSITORY`.
- Factory Method - the controllers and the domain classes `ORDER` and `RECEIPT` have a private constructor and can only be created through a static `create` method.
- Observer - the interface `ZKOF6_IF_ORDERS_VIEW` defines the event `items_requested`. The orders view raises it on a double click or on the toolbar button, and the order controller handles it. The view does not know the controller.
- Facade - `ZKOF6_IF_RECEIPT_SERVICE` gives the controller a few methods and hides the validator, the lock and the repositories behind them.
- Passive View - the views only display data and forward events, and every decision is made in the controllers.

## Posting a receipt

Submitting a receipt is the most sensitive operation, because two users could be receiving goods for the same order at the same time. The method `handle_submit` of the receipt service therefore works in the following order.

1. It runs the first validation. These checks are cheap and need no lock, so an obviously wrong receipt is rejected before the order is locked.
2. It locks the order with an enqueue lock.
3. It reads the order from the database again and validates the receipt a second time. Another user may have received goods between the first validation and the lock, so the first check alone is not reliable.
4. It takes the next receipt number from the number range, calculates the new order status and posts the data with the function module `ZKOF6_POST_RECEIPT` called `IN UPDATE TASK`.
5. It calls `COMMIT WORK AND WAIT`, which is wrapped in the transaction class, and then releases the lock.

If an exception occurs after the lock has been set, the `CLEANUP` block rolls the transaction back and releases the lock.

## Interfaces and testing

The controller creates the concrete objects and passes them to the service as references typed with interfaces, which is an upcast. The service therefore only knows interfaces, and the unit tests of the service can replace the repositories, the lock and the transaction with test doubles created by `cl_abap_testdouble`. The test double is returned as a generic reference, so the tests convert it to the interface type with `CAST`. This downcast appears only in the test code.

The unit tests cover the classes that contain business logic, which are `ZKOF6_CL_RECEIPT_SERVICE`, `ZKOF6_CL_RECEIPT_VALIDATOR` and `ZKOF6_CL_ORDER`. The repositories only wrap SQL statements, so they have no unit tests of their own. The domain classes `ORDER` and `RECEIPT` have no interfaces and are used directly in the service tests, because they have no dependencies that would need to be replaced.

## Exception handling

All application exceptions inherit from the abstract class `ZKOF6_CX_ERROR`, which in turn inherits from `CX_STATIC_CHECK`. Because of this, the compiler requires every caller to either catch such an exception or declare it in the `RAISING` clause. The lower layers only raise exceptions, and each exception carries the key of a message from the message class `ZKOF6_EW_MSG`. The controller catches `ZKOF6_CX_ERROR` and passes it to the view, which displays the message. The business logic therefore does not depend on the user interface.

## Data model

The application uses seven custom tables.

| Table | Content |
|---|---|
| `ZKOF6_D_MANUFACT` | manufacturers |
| `ZKOF6_D_PRODUCT` | products with manufacturer, unit of measure and warehouse type |
| `ZKOF6_D_PROD_T` | product texts |
| `ZKOF6_D_ORDER_H` | order headers with the status NEW, PARTIAL or COMPLETED |
| `ZKOF6_D_ORDER_I` | order items |
| `ZKOF6_D_RECP_H` | receipt headers, several per order |
| `ZKOF6_D_RECP_I` | receipt items |

## Repository contents

The repository is in abapGit format and the sources are in the `src` folder. It contains the classes (`zkof6_cl_*`), the exception classes (`zkof6_cx_*`), the interfaces (`zkof6_if_*`), the two programs with their includes (`zkof6_r_main_oo*` and `zkof6_r_order_status*`), the message class `zkof6_ew_msg` and the transaction `zkof6_receive_ord_oo`. The database tables, the update function module `ZKOF6_POST_RECEIPT`, the lock object `EZKOF6_ORDER` and the number range object `ZKOF6_REC` that the code uses are not part of this repository, so the application cannot be run from it alone. The repository shows the object-oriented design and the source code.

The texts and messages are maintained only in English, so the application has to be started with the logon language EN.

## Possible further development

- Editable receipt items - an ALV view in `ZKOF6_CL_RECEIPT_VIEW` that lets the user change the items of the current receipt before submitting it.
- Application factory - a separate factory class that creates all concrete objects. The controllers would then depend only on interfaces, whereas at the moment they act as the composition root themselves.
