module Controller
  module Api
    module RentalLocationController

      def self.registered(app)

        #
        # REST API end-point to list all rental locations
        # Following the pattern of other controllers in the project
        #
        app.get '/api/rental_locations' do

          use_case = UseCase::RentalLocation::ListRentalLocationsUseCase.new(
            Repository::RentalLocationRepository.new, 
            logger
          )
          result = use_case.perform(params)

          if result.success?
            content_type :json
            # Use the serializer to create a basic object with no dependencies on the ORM
            serializer = Controller::Serializer::BaseSerializer.new
            data = result.data.map { |rental_location| serializer.serialize(rental_location) }
            data.to_json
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