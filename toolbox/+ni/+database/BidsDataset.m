classdef BidsDataset < ni.database.internal.BidsDataset
	properties (GetAccess = public, SetAccess = immutable)
		derivative(1,:)		ni.database.BidsDerivatives
	end

	methods (Access = public)
		function this = BidsDataset (folder, arg)
			arguments
				folder(1,1)			string {mustBeFolder}
			end

			arguments
				arg.Create(1,1)			logical = false
				arg.Derivatives(1,:)	string = string.empty
			end

			this = this@ni.database.internal.BidsDataset(folder, 'Create', arg.Create);
			this.isDerivative = false;

			derivativesFolder = fullfile(folder, "derivatives");
			if isscalar(arg.Derivatives) && arg.Derivatives == "all"
				[~,d] = io.dir(derivativesFolder, FullPath=true);
				d = d(isfile(fullfile(d, 'dataset_description.json')));
				arg.Derivatives = d;
			else
				arg.Derivatives = io.abspath(arg.Derivatives, derivativesFolder);
			end
			for i=1:length(arg.Derivatives)
				this.derivative(i) = ni.database.BidsDerivatives(this, ...
					arg.Derivatives(i), 'Create', arg.Create);
			end
		end
	end

	methods (Access = public)
		function db = getDerivative (this, name)
			arguments
				this(1,1)	ni.database.BidsDataset
				name(1,:)	string
			end

			[ex, j] = ismember(name, string([this.derivative.tag]));
			if ~all(ex)
				error('Derivative "%s" not found.', find(~ex,1,'last'));
			end
			db = this.derivative(j);
		end
	end
end
