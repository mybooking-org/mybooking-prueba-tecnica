module Service
  #
  # Service responsible for retrieving pricing data (categories + prices)
  # Following the pattern of ListPricesService
  #
  class PricingService

    #
    # Retrieve pricing data based on filters
    #
    # @param [Hash] filters
    # @return [Array<Hash>]
    #
    def retrieve(filters = {})
      # Build and execute SQL query to get pricing data
      results = build_and_execute_sql_query(filters)
      
      # Group results by category
      group_results_by_category(results)
    end

    private

    #
    # Build and execute SQL query based on filters
    #
    # @param [Hash] filters - All possible filters
    # @return [Array<Hash>]
    #
    def build_and_execute_sql_query(filters)
      sql = <<-SQL
        SELECT DISTINCT 
          c.id as category_id,
          c.code as category_code,
          c.name as category_name,
          p.id as price_id,
          p.units,
          p.price,
          p.time_measurement,
          p.included_km,
          p.extra_km_price,
          COALESCE(s.name, 'Sin temporada') as season_name,
          s.id as season_id,
          sd.name as season_definition_name,
          sd.id as season_definition_id,
          rt.name as rate_type_name,
          rt.id as rate_type_id,
          rl.name as rental_location_name,
          rl.id as rental_location_id
        FROM categories c
        INNER JOIN category_rental_location_rate_types crlrt ON c.id = crlrt.category_id
        INNER JOIN price_definitions pd ON crlrt.price_definition_id = pd.id
        INNER JOIN prices p ON pd.id = p.price_definition_id
        LEFT JOIN seasons s ON p.season_id = s.id
        LEFT JOIN season_definitions sd ON s.season_definition_id = sd.id
        LEFT JOIN rate_types rt ON crlrt.rate_type_id = rt.id
        LEFT JOIN rental_locations rl ON crlrt.rental_location_id = rl.id
        WHERE 1=1
      SQL

      params = []

      # Extract all possible filters
      rental_location_id = filters[:rental_location_id]
      rate_type_id = filters[:rate_type_id]
      season_definition_id = filters[:season_definition_id]
      season_id = filters[:season_id]
      time_measurement = filters[:time_measurement]
      category_id = filters[:category_id]
      price_definition_id = filters[:price_definition_id]
      units = filters[:units]
      min_price = filters[:min_price]
      max_price = filters[:max_price]

      # Apply filters dynamically
      if rental_location_id
        sql += " AND crlrt.rental_location_id = ?"
        params << rental_location_id
      end

      if rate_type_id
        sql += " AND crlrt.rate_type_id = ?"
        params << rate_type_id
      end

      if season_definition_id
        sql += " AND sd.id = ?"
        params << season_definition_id
      end

      if season_id
        sql += " AND p.season_id = ?"
        params << season_id
      end

      if time_measurement
        case time_measurement
        when 'months'
          sql += " AND pd.time_measurement_months = 1 AND p.time_measurement = 1"
        when 'days'
          sql += " AND pd.time_measurement_days = 1 AND p.time_measurement = 2"
        when 'hours'
          sql += " AND pd.time_measurement_hours = 1 AND p.time_measurement = 3"
        when 'minutes'
          sql += " AND pd.time_measurement_minutes = 1 AND p.time_measurement = 4"
        end
      end

      if category_id
        sql += " AND c.id = ?"
        params << category_id
      end

      if price_definition_id
        sql += " AND pd.id = ?"
        params << price_definition_id
      end

      if units
        sql += " AND p.units = ?"
        params << units
      end

      if min_price
        sql += " AND p.price >= ?"
        params << min_price
      end

      if max_price
        sql += " AND p.price <= ?"
        params << max_price
      end

      sql += " ORDER BY c.code, p.units ASC"

      # Execute query with parameters
      if params.any?
        Infraestructure::Query.run(sql, *params)
      else
        Infraestructure::Query.run(sql)
      end
    end

    #
    # Group query results by category
    #
    # @param [Array<Hash>] results
    # @return [Array<Hash>]
    #
    def group_results_by_category(results)
      categories_hash = {}

      results.each do |row|
        category_key = row['category_code']
        
        unless categories_hash[category_key]
          categories_hash[category_key] = {
            id: row['category_id'],
            code: row['category_code'],
            name: row['category_name'],
            prices: []
          }
        end

        # Add price to category
        categories_hash[category_key][:prices] << {
          id: row['price_id'],
          units: row['units'],
          price: row['price'].to_f,
          price_formatted: "€#{row['price'].to_f.round(2)}",
          time_measurement: row['time_measurement'],
          season_name: row['season_name'],
          season_id: row['season_id'],
          season_definition_name: row['season_definition_name'],
          season_definition_id: row['season_definition_id'],
          rate_type_name: row['rate_type_name'],
          rate_type_id: row['rate_type_id'],
          rental_location_name: row['rental_location_name'],
          rental_location_id: row['rental_location_id'],
          included_km: row['included_km'],
          extra_km_price: row['extra_km_price'] ? row['extra_km_price'].to_f : 0
        }
      end

      categories_hash.values
    end

  end
end