CREATE DATABASE FlooringBusinessDB;
USE FlooringBusinessDB;

CREATE TABLE Client (

	client_id INT AUTO_INCREMENT,
	first_name VARCHAR(50) NOT NULL,
	last_name VARCHAR(50) NOT NULL,
	address VARCHAR(255) NOT NULL,
	phone VARCHAR(20) NOT NULL,
	email VARCHAR(255) NOT NULL UNIQUE,
	payment_token VARCHAR(255),	

	PRIMARY KEY (client_id)

);

CREATE TABLE FlooringProduct (
	
	product_id INT AUTO_INCREMENT,
	product_name VARCHAR(100) NOT NULL,
	category VARCHAR(50) NOT NULL,
	brand VARCHAR(100) NOT NULL,
	material VARCHAR(100) NOT NULL,
	color VARCHAR(50) NOT NULL,
	unit_price DECIMAL(10,2) NOT NULL,
	pricing_unit VARCHAR(30) NOT NULL,
	dimensions VARCHAR(50),
	coverage_per_box DECIMAL(10,2),
	description VARCHAR(500),



	PRIMARY KEY (product_id),
	
	CHECK (unit_price >= 0),
	CHECK (coverage_per_box IS NULL OR coverage_per_box > 0)


);

CREATE TABLE FlooringRequest (

	request_id INT AUTO_INCREMENT,
	client_id INT NOT NULL,
	service_address VARCHAR(255) NOT NULL,
	preferred_date_start DATE,
	preferred_date_end DATE,
	budget DECIMAL(10,2),
	notes VARCHAR(500),
	status VARCHAR(30) NOT NULL,
	request_date DATETIME NOT NULL,

   
	PRIMARY KEY (request_id),
	FOREIGN KEY (client_id)
		REFERENCES Client(client_id),


	CHECK (budget IS NULL OR budget >= 0)
	

);

CREATE TABLE RequestArea (

	area_id INT AUTO_INCREMENT,
	request_id INT NOT NULL,
	area_name VARCHAR(50) NOT NULL,
	length DECIMAL(10,2),
	width DECIMAL(10,2),
	square_footage DECIMAL(10,2),
	product_id INT NOT NULL,
	current_flooring VARCHAR(50),
	removal_required BOOLEAN NOT NULL,
	installation_pattern VARCHAR(50),

	PRIMARY KEY (area_id),

	FOREIGN KEY (request_id)
		REFERENCES FlooringRequest(request_id),

	FOREIGN KEY (product_id)
		REFERENCES FlooringProduct(product_id),

	CHECK (length IS NULL OR length > 0),
	CHECK (width IS NULL OR width > 0),
	CHECK (square_footage IS NULL OR square_footage > 0)


);


CREATE TABLE RequestPhoto (

	photo_id INT AUTO_INCREMENT,
	request_id INT NOT NULL,
	photo_path VARCHAR(255) NOT NULL,


	PRIMARY KEY (photo_id),
	FOREIGN KEY (request_id)
		REFERENCES FlooringRequest(request_id)



);


CREATE TABLE Quote (

	quote_id INT AUTO_INCREMENT,
    	request_id INT NOT NULL,
    	version_number INT NOT NULL,
    	quote_date DATETIME NOT NULL,
    	material_cost DECIMAL(10,2) NOT NULL,
    	labor_cost DECIMAL(10,2) NOT NULL,
    	other_charges DECIMAL(10,2) DEFAULT 0,
    	discount DECIMAL(10,2) DEFAULT 0,
    	total_price DECIMAL(10,2) NOT NULL,
    	proposed_installation_date DATE,
    	status VARCHAR(30) NOT NULL,
    	notes VARCHAR(500),

    	PRIMARY KEY (quote_id),

    	FOREIGN KEY (request_id)
        	REFERENCES FlooringRequest(request_id),

    	UNIQUE (request_id, version_number),

    	CHECK (version_number > 0),
    	CHECK (material_cost >= 0),
    	CHECK (labor_cost >= 0),
    	CHECK (other_charges >= 0),
    	CHECK (discount >= 0),
    	CHECK (total_price >= 0)


);


CREATE TABLE QuoteItem (
	
	quote_item_id INT AUTO_INCREMENT,
    	quote_id INT NOT NULL,
    	description VARCHAR(255) NOT NULL,
    	product_id INT,
    	quantity DECIMAL(10,2) NOT NULL,
    	waste_percentage DECIMAL(5,2) DEFAULT 0,
   	unit_price DECIMAL(10,2) NOT NULL,
    	line_total DECIMAL(10,2) NOT NULL,

    	PRIMARY KEY (quote_item_id),

    	FOREIGN KEY (quote_id)
        	REFERENCES Quote(quote_id),

    	FOREIGN KEY (product_id)
        	REFERENCES FlooringProduct(product_id),

    	CHECK (quantity > 0),
    	CHECK (waste_percentage >= 0),
    	CHECK (unit_price >= 0),
    	CHECK (line_total >= 0)


);


CREATE TABLE Negotiation (

	negotiation_id INT AUTO_INCREMENT,
	request_id INT NOT NULL,
	quote_id INT,
	sender_type VARCHAR(20) NOT NULL,
    	message VARCHAR(1000) NOT NULL,
    	counterproposal_amount DECIMAL(10,2),
    	sent_at DATETIME NOT NULL,

    	PRIMARY KEY (negotiation_id),

    	FOREIGN KEY (request_id)
        	REFERENCES FlooringRequest(request_id),

    	FOREIGN KEY (quote_id)
        	REFERENCES Quote(quote_id),

    	CHECK (sender_type IN ('Client', 'Anna')),
    	CHECK (counterproposal_amount IS NULL OR counterproposal_amount >= 0)


);



CREATE TABLE FlooringOrder (

	order_id INT AUTO_INCREMENT,
    	accepted_quote_id INT NOT NULL,
    	actual_installation_date DATE,
    	completion_date DATE,
    	agreed_total DECIMAL(10,2) NOT NULL,
    	status VARCHAR(30) NOT NULL,
    	completion_notes VARCHAR(500),

   	 PRIMARY KEY (order_id),

    	FOREIGN KEY (accepted_quote_id)
        	REFERENCES Quote(quote_id),

    	UNIQUE (accepted_quote_id),

    	CHECK (agreed_total >= 0)

);


CREATE TABLE OrderArea (

	order_area_id INT AUTO_INCREMENT,
    	order_id INT NOT NULL,
    	area_name VARCHAR(50) NOT NULL,
    	square_footage DECIMAL(10,2) NOT NULL,

    	PRIMARY KEY (order_area_id),

    	FOREIGN KEY (order_id)
        	REFERENCES FlooringOrder(order_id),

    	CHECK (square_footage > 0)




);


CREATE TABLE OrderMaterial (

	order_material_id INT AUTO_INCREMENT,
    	order_id INT NOT NULL,
    	area_id INT NOT NULL,
    	product_id INT NOT NULL,
    	estimated_quantity DECIMAL(10,2) NOT NULL,
    	actual_quantity DECIMAL(10,2),
    	estimated_unit_price DECIMAL(10,2) NOT NULL,
    	actual_unit_price DECIMAL(10,2),

    	PRIMARY KEY (order_material_id),

    	FOREIGN KEY (order_id)
        	REFERENCES FlooringOrder(order_id),

    	FOREIGN KEY (area_id)
        	REFERENCES OrderArea(order_area_id),
	FOREIGN KEY (product_id)
        	REFERENCES FlooringProduct(product_id),

    	CHECK (estimated_quantity > 0),
    	CHECK (actual_quantity IS NULL OR actual_quantity >= 0),
    	CHECK (estimated_unit_price >= 0),
    	CHECK (actual_unit_price IS NULL OR actual_unit_price >= 0)


);



CREATE TABLE Bill (

	bill_id INT AUTO_INCREMENT,
    	order_id INT NOT NULL,
   	bill_date DATETIME NOT NULL,
    	status VARCHAR(30) NOT NULL,

    	PRIMARY KEY (bill_id),

    	FOREIGN KEY (order_id)
        	REFERENCES FlooringOrder(order_id)

);




CREATE TABLE BillVersion (

	bill_version_id INT AUTO_INCREMENT,
    	bill_id INT NOT NULL,
    	version_number INT NOT NULL,
    	issue_date DATETIME NOT NULL,
    	total_amount DECIMAL(10,2) NOT NULL,
    	due_date DATE NOT NULL,

    	PRIMARY KEY (bill_version_id),

    	FOREIGN KEY (bill_id)
        	REFERENCES Bill(bill_id),

    	UNIQUE (bill_id, version_number),

    	CHECK (version_number > 0),
    	CHECK (total_amount >= 0)

);

CREATE TABLE BillItem (

	bill_item_id INT AUTO_INCREMENT,
    	bill_version_id INT NOT NULL,
    	description VARCHAR(255) NOT NULL,
    	quantity DECIMAL(10,2) NOT NULL,
    	unit_price DECIMAL(10,2) NOT NULL,
    	line_total DECIMAL(10,2) NOT NULL,

    	PRIMARY KEY (bill_item_id),

    	FOREIGN KEY (bill_version_id)
        	REFERENCES BillVersion(bill_version_id),

    	CHECK (quantity > 0),
    	CHECK (unit_price >= 0),
    	CHECK (line_total >= 0)


);

CREATE TABLE BillDispute (

	dispute_id INT AUTO_INCREMENT,
    	bill_id INT NOT NULL,
    	bill_version_id INT NOT NULL,
    	client_note VARCHAR(1000) NOT NULL,
    	anna_response VARCHAR(1000),
    	dispute_date DATETIME NOT NULL,
    	status VARCHAR(30) NOT NULL,

    	PRIMARY KEY (dispute_id),

    	FOREIGN KEY (bill_id)
        	REFERENCES Bill(bill_id),

    	FOREIGN KEY (bill_version_id)
        	REFERENCES BillVersion(bill_version_id)



);

CREATE TABLE Payment (

	payment_id INT AUTO_INCREMENT,
   	bill_version_id INT NOT NULL,
	payment_date DATETIME NOT NULL,
    	amount_paid DECIMAL(10,2) NOT NULL,
    	payment_method VARCHAR(50) NOT NULL,
    	transaction_reference VARCHAR(255),

    	PRIMARY KEY (payment_id),

    	FOREIGN KEY (bill_version_id)
        	REFERENCES BillVersion(bill_version_id),

    	CHECK (amount_paid > 0)



);
