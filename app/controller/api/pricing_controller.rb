module Controller
  module Api
    module PricingController

      def self.registered(app)

        #
        # REST API end-point to get all pricing data (generic)
        # Following the pattern of sample-service endpoint
        #
        app.get '/api/pricing' do

          service = Service::PricingService.new
          use_case = UseCase::Pricing::GetAllPricingUseCase.new(service, logger)
          result = use_case.perform(params)

          if result.success?
            content_type :json
            result.data.to_json
          elsif !result.authorized?
            halt 401
          else
            halt 400, result.message.to_json
          end
        end

        #
        # REST API end-point to get pricing data by location and rate type
        # More restrictive use case
        #
        app.get '/api/pricing/by-location-and-rate-type' do

          service = Service::PricingService.new
          use_case = UseCase::Pricing::GetPricingByLocationAndRateTypeUseCase.new(service, logger)
          result = use_case.perform(params)

          if result.success?
            content_type :json
            result.data.to_json
          elsif !result.authorized?
            halt 401
          else
            halt 400, result.message.to_json
          end
        end

        #
        # REST API end-point to get daily pricing data only
        # Forces daily time measurement
        #
        app.get '/api/pricing/daily' do

          service = Service::PricingService.new
          use_case = UseCase::Pricing::GetDailyPricingUseCase.new(service, logger)
          result = use_case.perform(params)

          if result.success?
            content_type :json
            result.data.to_json
          elsif !result.authorized?
            halt 401
          else
            halt 400, result.message.to_json
          end
        end

      end

    end
  end
end