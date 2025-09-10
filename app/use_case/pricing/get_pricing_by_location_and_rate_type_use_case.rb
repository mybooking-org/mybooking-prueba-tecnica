module UseCase
  module Pricing
    #
    # Use case to get pricing data filtered by location and rate type
    # More restrictive than GetAllPricingUseCase
    #
    class GetPricingByLocationAndRateTypeUseCase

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
        @logger.info "GetPricingByLocationAndRateTypeUseCase - execute - data: #{data.inspect}"

        # Return the result
        return Result.new(success?: true, authorized?: true, data: data)

      end

      private

      def load_data

        @pricing_service.retrieve(@filters)

      end

      #
      # Process the parameters - Only allows location and rate type filters
      #
      # @return [Hash]
      #
      def process_params(params)

        # Only allow specific filters for this use case
        @filters = {}
        
        # Required filters
        unless params[:rental_location_id]
          return { valid: false, authorized: true, message: 'rental_location_id parameter is required' }
        end
        
        unless params[:rate_type_id]
          return { valid: false, authorized: true, message: 'rate_type_id parameter is required' }
        end

        @filters[:rental_location_id] = params[:rental_location_id]
        @filters[:rate_type_id] = params[:rate_type_id]

        # Optional filters allowed
        @filters[:time_measurement] = params[:time_measurement] if params[:time_measurement]
        @filters[:season_definition_id] = params[:season_definition_id] if params[:season_definition_id]
        @filters[:season_id] = params[:season_id] if params[:season_id]

        # Validate required parameters
        unless @filters[:rental_location_id].to_s.match?(/^\d+$/)
          return { valid: false, authorized: true, message: 'Invalid rental_location_id format' }
        end

        unless @filters[:rate_type_id].to_s.match?(/^\d+$/)
          return { valid: false, authorized: true, message: 'Invalid rate_type_id format' }
        end

        # Validate optional parameters
        if @filters[:season_definition_id] && !@filters[:season_definition_id].to_s.match?(/^\d+$/)
          return { valid: false, authorized: true, message: 'Invalid season_definition_id format' }
        end

        if @filters[:season_id] && !@filters[:season_id].to_s.match?(/^\d+$/)
          return { valid: false, authorized: true, message: 'Invalid season_id format' }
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