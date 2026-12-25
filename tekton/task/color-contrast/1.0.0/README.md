# Color contrast check

This Tekton task checks text and background colors against WCAG and stops the pipeline when a pair is too hard to read. Use it to guard the colors of a design system or a brand palette. It works on the colors you list and does not open your website.

## Install

```shell
kubectl apply -f https://raw.githubusercontent.com/OskarWiktor/arteontools/main/tekton/task/color-contrast/1.0.0/color-contrast.yaml
```

## Parameters

| Name | Description | Default |
| --- | --- | --- |
| `pairs` | Pairs written as `TEXT/BACKGROUND`, for example `#ffffff/#1d4ed8` or `fff/000` | required |
| `level` | `AA` or `AAA` | `AA` |
| `text-size` | `normal`, or `large` for text of at least 24 px, or 18.66 px in bold | `normal` |

| Limit | Normal text | Large text |
| --- | --- | --- |
| AA | 4.5:1 | 3:1 |
| AAA | 7:1 | 4.5:1 |

## Results

| Name | Description |
| --- | --- |
| `lowest-contrast` | The lowest contrast among the pairs, for example `4.54` |
| `failed` | The number of pairs below the limit |

## Example

```yaml
apiVersion: tekton.dev/v1
kind: TaskRun
metadata:
  generateName: color-contrast-
spec:
  taskRef:
    name: color-contrast
  params:
    - name: pairs
      value:
        - "#ffffff/#1d4ed8"
        - "#767676/#ffffff"
```

The log shows every pair:

```
pass  #ffffff on #1d4ed8  6.70:1
pass  #767676 on #ffffff  4.54:1
0 of 2 pairs below 4.5:1
```

Colors with transparency and names such as `red` are not accepted. The task ends with an error when a pair is not written correctly, so a typo does not pass unnoticed.

To find a color that passes, use the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) on [ArteonTools](https://arteontools.com).
