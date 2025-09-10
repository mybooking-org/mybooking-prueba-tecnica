module Controller
  module Api
    module SwaggerController

      def self.registered(app)

        #
        # Swagger UI endpoint
        #
        app.get '/swagger' do
          content_type :html
          <<-HTML
<!DOCTYPE html>
<html>
<head>
  <title>MyBooking API Documentation</title>
  <link rel="stylesheet" type="text/css" href="https://unpkg.com/swagger-ui-dist@4.15.5/swagger-ui.css" />
</head>
<body>
  <div id="swagger-ui"></div>
  <script src="https://unpkg.com/swagger-ui-dist@4.15.5/swagger-ui-bundle.js"></script>
  <script>
    SwaggerUIBundle({
      url: '/swagger.json',
      dom_id: '#swagger-ui',
      presets: [
        SwaggerUIBundle.presets.apis,
        SwaggerUIBundle.presets.standalone
      ]
    });
  </script>
</body>
</html>
          HTML
        end

        #
        # Swagger JSON specification
        #
        app.get '/swagger.json' do
          content_type :json
          {
            "openapi": "3.0.0",
            "info": {
              "title": "MyBooking API",
              "version": "1.0.0",
              "description": "API for managing rental locations and pricing"
            },
            "servers": [
              {
                "url": "http://localhost:9292",
                "description": "Development server"
              }
            ],
            "tags": [
              {
                "name": "Rental Locations",
                "description": "Operations related to rental locations"
              },
              {
                "name": "Sample",
                "description": "Sample operations for testing and reference"
              },
              {
                "name": "Pricing",
                "description": "Operations related to pricing data and categories"
              }
            ],
            "paths": {
              "/api/rental_locations": {
                "get": {
                  "summary": "List all rental locations",
                  "description": "Returns a list of all rental locations",
                  "operationId": "listRentalLocations",
                  "tags": ["Rental Locations"],
                  "responses": {
                    "200": {
                      "description": "successful operation",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "array",
                            "items": {
                              "$ref": "#/components/schemas/RentalLocation"
                            }
                          }
                        }
                      }
                    },
                    "400": {
                      "description": "Bad request"
                    },
                    "401": {
                      "description": "Unauthorized"
                    }
                  }
                }
              },
              "/api/sample-service": {
                "get": {
                  "summary": "Sample service endpoint",
                  "description": "Returns sample data using a service with SQL query",
                  "operationId": "getSampleService",
                  "tags": ["Sample"],
                  "parameters": [
                    {
                      "name": "rental_location_id",
                      "in": "query",
                      "description": "Filter by rental location ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    }
                  ],
                  "responses": {
                    "200": {
                      "description": "successful operation",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "array",
                            "items": {
                              "type": "object"
                            }
                          }
                        }
                      }
                    },
                    "400": {
                      "description": "Bad request",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "object",
                            "properties": {
                              "error": {
                                "type": "string",
                                "description": "Error message"
                              }
                            }
                          }
                        }
                      }
                    },
                    "401": {
                      "description": "Unauthorized"
                    }
                  }
                }
              },
              "/api/pricing": {
                "get": {
                  "summary": "Get all pricing data (generic)",
                  "description": "Returns categories with their associated prices using SQL service. Supports all possible filters: rental location, rate type, season definition, season, time measurement, category, price definition, units, and price range.",
                  "operationId": "getAllPricing",
                  "tags": ["Pricing"],
                  "parameters": [
                    {
                      "name": "rental_location_id",
                      "in": "query",
                      "description": "Filter by rental location ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "rate_type_id",
                      "in": "query",
                      "description": "Filter by rate type ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "season_definition_id",
                      "in": "query",
                      "description": "Filter by season definition ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "season_id",
                      "in": "query",
                      "description": "Filter by specific season ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "time_measurement",
                      "in": "query",
                      "description": "Filter by time measurement unit",
                      "required": false,
                      "schema": {
                        "type": "string",
                        "enum": ["months", "days", "hours", "minutes"]
                      }
                    },
                    {
                      "name": "category_id",
                      "in": "query",
                      "description": "Filter by category ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "price_definition_id",
                      "in": "query",
                      "description": "Filter by price definition ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "units",
                      "in": "query",
                      "description": "Filter by number of units",
                      "required": false,
                      "schema": {
                        "type": "integer"
                      }
                    },
                    {
                      "name": "min_price",
                      "in": "query",
                      "description": "Filter by minimum price",
                      "required": false,
                      "schema": {
                        "type": "number",
                        "format": "decimal"
                      }
                    },
                    {
                      "name": "max_price",
                      "in": "query",
                      "description": "Filter by maximum price",
                      "required": false,
                      "schema": {
                        "type": "number",
                        "format": "decimal"
                      }
                    }
                  ],
                  "responses": {
                    "200": {
                      "description": "successful operation",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "array",
                            "items": {
                              "$ref": "#/components/schemas/PricingCategory"
                            }
                          }
                        }
                      }
                    },
                    "400": {
                      "description": "Bad request",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "object",
                            "properties": {
                              "error": {
                                "type": "string",
                                "description": "Error message"
                              }
                            }
                          }
                        }
                      }
                    },
                    "401": {
                      "description": "Unauthorized"
                    }
                  }
                }
              },
              "/api/pricing/by-location-and-rate-type": {
                "get": {
                  "summary": "Get pricing data by location and rate type",
                  "description": "Returns pricing data filtered by rental location and rate type. Requires both rental_location_id and rate_type_id parameters. Allows optional season and time measurement filters.",
                  "operationId": "getPricingByLocationAndRateType",
                  "tags": ["Pricing"],
                  "parameters": [
                    {
                      "name": "rental_location_id",
                      "in": "query",
                      "description": "Rental location ID (required)",
                      "required": true,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "rate_type_id",
                      "in": "query",
                      "description": "Rate type ID (required)",
                      "required": true,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "season_definition_id",
                      "in": "query",
                      "description": "Filter by season definition ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "season_id",
                      "in": "query",
                      "description": "Filter by specific season ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "time_measurement",
                      "in": "query",
                      "description": "Filter by time measurement unit",
                      "required": false,
                      "schema": {
                        "type": "string",
                        "enum": ["months", "days", "hours", "minutes"]
                      }
                    }
                  ],
                  "responses": {
                    "200": {
                      "description": "successful operation",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "array",
                            "items": {
                              "$ref": "#/components/schemas/PricingCategory"
                            }
                          }
                        }
                      }
                    },
                    "400": {
                      "description": "Bad request - rental_location_id and rate_type_id parameters are required",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "object",
                            "properties": {
                              "error": {
                                "type": "string",
                                "description": "Error message"
                              }
                            }
                          }
                        }
                      }
                    },
                    "401": {
                      "description": "Unauthorized"
                    }
                  }
                }
              },
              "/api/pricing/daily": {
                "get": {
                  "summary": "Get daily pricing data only",
                  "description": "Returns pricing data restricted to daily rates only. Forces time_measurement to 'days'. Useful for getting only daily pricing information.",
                  "operationId": "getDailyPricing",
                  "tags": ["Pricing"],
                  "parameters": [
                    {
                      "name": "rental_location_id",
                      "in": "query",
                      "description": "Filter by rental location ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "rate_type_id",
                      "in": "query",
                      "description": "Filter by rate type ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "season_definition_id",
                      "in": "query",
                      "description": "Filter by season definition ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "season_id",
                      "in": "query",
                      "description": "Filter by specific season ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    },
                    {
                      "name": "category_id",
                      "in": "query",
                      "description": "Filter by category ID",
                      "required": false,
                      "schema": {
                        "type": "integer",
                        "format": "int64"
                      }
                    }
                  ],
                  "responses": {
                    "200": {
                      "description": "successful operation",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "array",
                            "items": {
                              "$ref": "#/components/schemas/PricingCategory"
                            }
                          }
                        }
                      }
                    },
                    "400": {
                      "description": "Bad request",
                      "content": {
                        "application/json": {
                          "schema": {
                            "type": "object",
                            "properties": {
                              "error": {
                                "type": "string",
                                "description": "Error message"
                              }
                            }
                          }
                        }
                      }
                    },
                    "401": {
                      "description": "Unauthorized"
                    }
                  }
                }
              }
            },
            "components": {
              "schemas": {
                "RentalLocation": {
                  "type": "object",
                  "properties": {
                    "id": {
                      "type": "integer",
                      "description": "Unique identifier for the rental location"
                    },
                    "name": {
                      "type": "string",
                      "description": "Name of the rental location"
                    }
                  },
                  "required": ["id", "name"]
                },
                "PricingCategory": {
                  "type": "object",
                  "properties": {
                    "id": {
                      "type": "integer",
                      "description": "Unique identifier for the category"
                    },
                    "code": {
                      "type": "string",
                      "description": "Category code",
                      "maxLength": 20
                    },
                    "name": {
                      "type": "string",
                      "description": "Category name",
                      "maxLength": 255
                    },
                    "prices": {
                      "type": "array",
                      "description": "List of prices for this category",
                      "items": {
                        "type": "object",
                        "properties": {
                          "id": {
                            "type": "integer",
                            "description": "Price ID"
                          },
                          "units": {
                            "type": "integer",
                            "description": "Number of units"
                          },
                          "price": {
                            "type": "number",
                            "format": "decimal",
                            "description": "Price amount"
                          },
                          "price_formatted": {
                            "type": "string",
                            "description": "Formatted price with currency"
                          },
                          "time_measurement": {
                            "type": "string",
                            "description": "Time measurement unit"
                          },
                          "season_name": {
                            "type": "string",
                            "description": "Name of the season"
                          },
                          "season_id": {
                            "type": "integer",
                            "description": "Season ID"
                          },
                          "season_definition_name": {
                            "type": "string",
                            "description": "Name of the season definition"
                          },
                          "season_definition_id": {
                            "type": "integer",
                            "description": "Season definition ID"
                          },
                          "rate_type_name": {
                            "type": "string",
                            "description": "Name of the rate type"
                          },
                          "rate_type_id": {
                            "type": "integer",
                            "description": "Rate type ID"
                          },
                          "rental_location_name": {
                            "type": "string",
                            "description": "Name of the rental location"
                          },
                          "rental_location_id": {
                            "type": "integer",
                            "description": "Rental location ID"
                          },
                          "included_km": {
                            "type": "integer",
                            "description": "Included kilometers"
                          },
                          "extra_km_price": {
                            "type": "number",
                            "format": "decimal",
                            "description": "Price per extra kilometer"
                          }
                        }
                      }
                    }
                  },
                  "required": ["id", "code", "name", "prices"]
                }
              }
            }
          }.to_json
        end

      end

    end
  end
end