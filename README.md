# BIL Neuroimaging BIDS Toolbox

Find brain images in [BIDS](https://bids.neuroimaging.io) datasets and open them in MATLAB with their events and metadata.

- [Open a dataset](#open-a-dataset)
- [Search](#search)
- [Use the scans](#use-the-scans)
- [Limits](#limits)

[bids-matlab](https://github.com/bids-standard/bids-matlab) is another toolbox that reads and queries BIDS datasets, and does not depend on others. Here, scans become objects of the BIL Neuroimaging Data Toolbox, ready to be processed and analyzed.

## Requirements

- MATLAB R2024b or later
- [BIL Neuroimaging Data Toolbox](https://github.com/sapienza-brain-imaging-lab/bil-neuroimaging-data) and the toolboxes it needs
- [Simple Log Toolbox](https://github.com/sapienza-brain-imaging-lab/matlab-simple-log)

## Open a dataset

```matlab
bids = ni.database.BidsDataset("study", Derivatives="fmriprep");
subjects(bids)
tasks(bids)

prep = getDerivative(bids, "fmriprep");
```

`Derivatives` is a list of folders in `study/derivatives`, or `"all"`. All that follows works in the same way on the original data and on the derivatives.

## Search

```matlab
scan = scans(bids, subject="01", suffix="bold");
scan = scans(prep, task="faces", space="MNI152NLin6Asym", suffix="bold");
```

Scans can be searched by `subject`, `session`, `suffix`, `extension` and by the entities of BIDS, with their full name: `task`, `run`, `space`, `description`, `direction`...

For other conditions than equality, use `query`:

```matlab
scan = scans(bids, subject=query.in(["01", "02"]), suffix=query.ne("bold"));
scan = scans(bids, task=query.regex("^fa"));
```

`query.not`, `query.or`, `query.lt`, `query.gt` and others are also available. `subjects`, `sessions`, `groups` and `tasks` accept conditions too.

## Use the scans

```matlab
scan = scans(bids, subject="01", task="faces", suffix="bold");
scan = scan(1);

fileName(scan)
info = metadata(scan);         % the JSON files, with inherited values
info.RepetitionTime

trials = protocol(scan);       % the events
trials.condition

series = reference(scan);      % an object of the Data Toolbox
D = getDataset(series);
```

With the [BIL Neuroimaging Analysis Toolbox](https://github.com/sapienza-brain-imaging-lab/bil-neuroimaging-analysis), `glm(series)` builds a model from the scan and its events.

## Limits

- The list of the scans is saved in a file `bids.mat` in the dataset, to open it faster. Call `reindex(bids)` after adding or removing files.
- Files with names out of the BIDS order of entities, or in a space that the toolbox does not know, are skipped with a warning.
- The toolbox does not validate datasets: use the [BIDS validator](https://github.com/bids-standard/bids-validator).

## License

This project is licensed under the BSD 3-Clause License - see the [LICENSE](toolbox/LICENSE) file for details.
