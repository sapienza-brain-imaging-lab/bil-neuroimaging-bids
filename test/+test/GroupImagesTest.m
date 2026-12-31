classdef GroupImagesTest < matlab.unittest.TestCase
	%GROUPIMAGESTEST Test the images of a group, which have no subject

	methods (Test)
		function surfacesOfTheGroup (this)
			fixture = this.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
			folder = string(fixture.Folder);
			writelines("{""Name"": ""Test"", ""BIDSVersion"": ""1.9.0""}", fullfile(folder, "dataset_description.json"));
			surfaces = ["midthickness", "vinflated", "flat"];
			for prefix=["sub-01", "group-all"]
				anat = fullfile(folder, prefix, "anat");
				mkdir(anat);
				entity = "";
				if prefix == "sub-01", entity = "sub-01_"; end
				writelines("", fullfile(anat, entity + "space-fsLR_den-32k_sulc.dscalar.nii"));
				for hemi=["L", "R"]
					for surface=surfaces
						writelines("", fullfile(anat, entity + "hemi-" + hemi + "_space-MNI152NLin6Asym_den-32k_" + surface + ".surf.gii"));
					end
				end
			end

			db = ni.database.BidsDataset(folder);
			for subject=[string(missing), "01"]
				map = reference(scans(db, struct(subject=subject, suffix="sulc")));
				this.assertNumElements(map, 1);
				pair = map.surfaceSet.surfacePair;
				this.verifyEqual(sort(string([pair.geometricType])), ["Flat", "MidThickness", "VeryInflated"]);
				flat = pair([pair.geometricType] == ni.space.surface.GeometricType.Flat);
				this.verifyEqual(flat.leftHemisphere.topologicalType, ni.space.surface.TopologicalType.Cut);
			end
		end
	end
end
