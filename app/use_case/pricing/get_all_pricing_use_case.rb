module UseCase
  module Pricing
    #
    # Use case to get all pricing data (generic)
    # Following the pattern of SampleServiceUseCase
    #
    class GetAllPricingUseCase

      Result = Struct.new(:success?, :authorized?, :data, :message, keyword_init: true)

      #
      # Initialize the use case
      #
      # @param [Service::PricingService] pricing_service
      # @param [Logger] logger
      #
      def initialize(pricing_service, logger)
        @pricing_service = pricing_service
        @logger = logger
      end

      #
      # Perform the use case
      #
      # @param [Hash] params
      #
      # @return [Result]
      #
      def perform(params)

        processed_params = process_params(params)

        # Check valid
        unless processed_params[:valid]
          return Result.new(success?: false, authorized?: true, message: processed_params[:message])
        end

        # Check authorization
        unless processed_params[:authorized]
          return Result.new(success?: true, authorized?: false, message: 'Not authorized')
        end

        data = self.load_data
        @logger.info "GetAllPricingUseCase - execute - data: #{data.inspect}"

        # Return the result
        return Result.new(success?: true, authorized?: true, data: data)

      end

      private

      def load_data

        @pricing_service.retrieve(@filters)

      end

      #
      # Process the parameters - Generic pricing allows all filters
      #
      # @return [Hash]
      #
      def process_params(params)

        # Extract all possible filter parameters
        @filters = {}
        @filters[:rental_location_id] = params[:rental_location_id] if params[:rental_location_id]
        @filters[:rate_type_id] = params[:rate_type_id] if params[:rate_type_id]
        @filters[:season_definition_id] = params[:season_definition_id] if params[:season_definition_id]
        @filters[:season_id] = params[:season_id] if params[:season_id]
        @filters[:time_measurement] = params[:time_measurement] if params[:time_measurement]
        @filters[:category_id] = params[:category_id] if params[:category_id]
        @filters[:price_definition_id] = params[:price_definition_id] if params[:price_definition_id]
        @filters[:units] = params[:units] if params[:units]
        @filters[:min_price] = params[:min_price] if params[:min_price]
        @filters[:max_price] = params[:max_price] if params[:max_price]

        # Validate numeric parameters
        numeric_params = [:rental_location_id, :rate_type_id, :season_definition_id, :season_id, :category_id, :price_definition_id, :units]
        numeric_params.each do |param|
          if @filters[param] && !@filters[param].to_s.match?(/^\d+$/)
            return { valid: false, authorized: true, message: "Invalid #{param} format" }
          end
        end

        # Validate price parameters
        if @filters[:min_price] && !@filters[:min_price].to_s.match?(/^\d+(\.\d+)?$/)
          return { valid: false, authorized: true, message: 'Invalid min_price format' }
        end

        if @filters[:max_price] && !@filters[:max_price].to_s.match?(/^\d+(\.\d+)?$/)
          return { valid: false, authorized: true, message: 'Invalid max_price format' }
        end

        # Validate time_measurement if provided
        if @filters[:time_measurement] && !['months', 'days', 'hours', 'minutes'].include?(@filters[:time_measurement])
          return { valid: false, authorized: true, message: 'Invalid time_measurement. Must be: months, days, hours, or minutes' }
        end

        return { valid: true, authorized: true }

      end

    end
  end
end