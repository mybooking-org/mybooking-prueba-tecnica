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
            "paths": {
              "/api/rental_locations": {
                "get": {
                  "summary": "List all rental locations",
                  "description": "Returns a list of all rental locations",
                  "operationId": "listRentalLocations",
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
                }
              }
            }
          }.to_json
        end

      end

    end
  end
end