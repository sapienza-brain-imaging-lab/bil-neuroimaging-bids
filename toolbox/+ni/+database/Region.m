classdef (HandleCompatible) Region < ni.database.internal.DatabaseItem
	properties (Access = protected, Constant)
		defaultProps			= ["id","name","subject","space"]
	end
	
	methods (Access = ?ni.database.internal.DatabaseItem)
		function this = Region
		end
	end

	methods (Access = public, Sealed)
		function R = reference (this)
			arguments
				this(1,:)		ni.database.Region
			end

			if isempty(this)
				R = ni.reference.dataset.Map.empty;
			else
				R = getReference([this.database], this);
			end
		end

	end
end
