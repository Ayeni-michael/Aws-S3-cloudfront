# Website files

Put the files you uploaded to the S3 bucket here before publishing the repo, for example:

```
site/
├── index.html
├── style.css
└── images/
    └── hero.png
```

The bucket layout must match the paths used in the HTML (S3 keys are case-sensitive). The hero image path in `index.html` and the key in the bucket must be identical, for example `images/hero.png`.
